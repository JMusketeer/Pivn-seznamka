import { prisma } from '../lib/prisma.js';
import { getPragueToday } from '../utils/dateUtils.js';

const MIN_GROUP_SIZE = 3;
const MAX_GROUP_SIZE = 6;

/**
 * Určí cílovou velikost skupiny na základě preference uživatele.
 * 1 -> 3 lidi (malá skupina)
 * 2 -> 4 lidi (střední skupina)
 * 3 -> 6 lidí (velká skupina)
 * null -> MAX_GROUP_SIZE (je mi to jedno, zaplňte to)
 */
const getTargetSize = (req) => {
  const pref = req.numOfPeople;
  if (pref === 1) return 3;
  if (pref === 2) return 4;
  if (pref === 3) return 6;
  return MAX_GROUP_SIZE;
};

/**
 * Porovnávací funkce pro řazení requestů podle priorit:
 * 1. Jazyk
 * 2. Velikost skupiny (numOfPeople)
 * 3. Počet piv (numOfBeers)
 */
const compareRequests = (a, b) => {
  // 1. Jazyk
  const langA = a.idPreferredLanguage || 0;
  const langB = b.idPreferredLanguage || 0;
  if (langA !== langB) return langA - langB;

  // 2. Velikost skupiny (numOfPeople) - řadíme podobné k sobě (null/0 na začátek)
  const sizeA = a.numOfPeople || 0;
  const sizeB = b.numOfPeople || 0;
  if (sizeA !== sizeB) return sizeA - sizeB;

  // 3. Počet piv (numOfBeers) - sestupně (pivaři k sobě)
  return (b.numOfBeers || 0) - (a.numOfBeers || 0);
};




/**
 * Spustí párování pro daný den.
 * Logika je robustní vůči nedostatku uživatelů a chybějícím preferencím.
 */
export const runMatching = async () => {
  console.log('Spouštím pokročilé párování skupin...');
  
  const today = getPragueToday();

  // 1. Načteme všechny requesty pro dnešek, které ještě nemají skupinu
  const requests = await prisma.request.findMany({
    where: {
      date: today,
      idGroup: null,
    },
    include: {
      user: {
        include: { gender: true }
      }
    }
  });

  console.log(`Nalezeno ${requests.length} requestů k párování.`);

  // 2. Rozdělení podle lokace (Hard constraint - přes to nejede vlak)
  const locationBuckets = {};
  for (const req of requests) {
    const locId = req.idLocation;
    if (!locationBuckets[locId]) locationBuckets[locId] = [];
    locationBuckets[locId].push(req);
  }

  // 3. Zpracování každé lokace zvlášť
  for (const locId in locationBuckets) {
    await processLocationBucket(parseInt(locId), locationBuckets[locId]);
  }

  console.log('Párování dokončeno.');
};

/**
 * Zpracuje jednu lokaci.
 * Řeší priority: Striktní Gender > Jazyk > Počet piv.
 */
async function processLocationBucket(locId, requests) {
  // Rozdělíme na "Strict Gender" (chtějí sameGender) a "Open"
  const strictMales = [];
  const strictFemales = [];
  const flexiblePool = [];

  for (const req of requests) {
    const genderId = req.user.idGender;
    const wantsSameGender = req.sameGender === true;

    if (wantsSameGender && genderId === 1) {
      strictMales.push(req);
    } else if (wantsSameGender && genderId === 2) {
      strictFemales.push(req);
    } else {
      // Všichni ostatní:
      // - sameGender = false
      // - sameGender = null (nezadáno)
      // - neznámé pohlaví
      flexiblePool.push(req);
    }
  }

  // Helper funkce: Najde a odebere vhodného uživatele z flexible poolu
  // Používá se pro doplnění striktních skupin, když je málo lidí.
  const stealFlexibleUser = (targetGenderId, preferredLanguageId) => {
    // 1. Priorita: Stejné pohlaví A stejný jazyk
    let index = flexiblePool.findIndex(r => 
      r.user.idGender === targetGenderId && 
      (r.idPreferredLanguage === preferredLanguageId || r.idPreferredLanguage === null)
    );

    // 2. Fallback: Stejné pohlaví, JAKÝKOLIV jazyk (když je nouze)
    if (index === -1) {
      index = flexiblePool.findIndex(r => r.user.idGender === targetGenderId);
    }

    if (index !== -1) {
      return flexiblePool.splice(index, 1)[0];
    }
    return null; // Nikdo vhodný nebyl nalezen
  };

  // 1. Zpracování Striktních Mužů
  await processStrictPool(strictMales, 1, locId, stealFlexibleUser);

  // 2. Zpracování Striktních Žen
  await processStrictPool(strictFemales, 2, locId, stealFlexibleUser);

  // 3. Zpracování Zbytku (Flexible)
  // Zde už neřešíme gender, mícháme vše dohromady.
  // Seřadíme primárně podle jazyka, sekundárně podle počtu piv.
  // Tím zajistíme, že jazykové skupiny budou u sebe, ale pokud to nevyjde, smíchají se.
  flexiblePool.sort(compareRequests);

  // Vytváření skupin z flexible poolu
  let currentGroup = [];
  let lastGroupId = null; // ID poslední vytvořené skupiny v této iteraci

  while (flexiblePool.length > 0) {
    currentGroup.push(flexiblePool.shift());

    // Určíme cílovou velikost podle "lídra" (prvního ve skupině)
    const leader = currentGroup[0];
    const targetSize = getTargetSize(leader);

    if (currentGroup.length >= targetSize) {
      lastGroupId = await saveGroup(currentGroup, locId);
      currentGroup = [];
    }
  }

  // Zpracování posledního zbytku
  if (currentGroup.length > 0) {
    // Pokud je zbytek malý (1-2 lidi) a máme předchozí skupinu, přidáme je k ní
    // I když tím mírně překročíme targetSize, je to lepší než nechat lidi samotné.
    if (currentGroup.length < MIN_GROUP_SIZE && lastGroupId) {
      await addRequestsToGroup(currentGroup, lastGroupId);
    } else {
      // Jinak vytvoříme novou (malou) skupinu
      await saveGroup(currentGroup, locId);
    }
  }
}

/**
 * Zpracuje pool uživatelů se striktním požadavkem na pohlaví.
 */
async function processStrictPool(strictPool, genderId, locId, stealFunc) {
  // Seřadíme podle jazyka, abychom primárně párovali stejné jazyky
  strictPool.sort(compareRequests);

  let currentGroup = [];

  while (strictPool.length > 0) {
    // Zakladatel skupiny
    const leader = strictPool.shift();
    currentGroup.push(leader);
    const targetLang = leader.idPreferredLanguage;
    const targetSize = getTargetSize(leader);

    // Doplňujeme skupinu do MAX kapacity
    while (currentGroup.length < targetSize) {
      // A. Hledáme dalšího striktního uživatele
      // Zkusíme najít někoho se stejným jazykem
      let nextIdx = strictPool.findIndex(r => r.idPreferredLanguage === targetLang);
      
      // Pokud nemáme stejný jazyk, ale skupina je stále pod MINimem, vezmeme i jiný jazyk (lepší než nic)
      if (nextIdx === -1 && currentGroup.length < MIN_GROUP_SIZE && strictPool.length > 0) {
        nextIdx = 0; 
      }

      if (nextIdx !== -1) {
        // Našli jsme striktního parťáka
        currentGroup.push(strictPool.splice(nextIdx, 1)[0]);
      } else {
        // B. Došli striktní lidi. Musíme krást z flexible poolu?
        // Krademe pouze pokud nemáme naplněno MINimum.
        if (currentGroup.length < MIN_GROUP_SIZE) {
          const stolenUser = stealFunc(genderId, targetLang);
          if (stolenUser) {
            currentGroup.push(stolenUser);
          } else {
            // Nemáme koho ukrást. Skupina zůstane malá.
            break;
          }
        } else {
          // Máme alespoň MINimum, takže můžeme uzavřít a nechat flexible lidi pro ostatní.
          break;
        }
      }
    }

    await saveGroup(currentGroup, locId);
    currentGroup = [];
  }
}

/**
 * Uloží skupinu do DB a aktualizuje requesty.
 */
async function saveGroup(groupRequests, idLocation) {
  if (groupRequests.length === 0) return;

  // Vytvoříme skupinu
  const group = await prisma.group.create({
    data: {
      idLocation: idLocation,
      lock: false, // Skupina je otevřená pro hlasování
    }
  });

  // Aktualizujeme requesty s ID nové skupiny
  const requestIds = groupRequests.map(r => r.id);
  await prisma.request.updateMany({
    where: { id: { in: requestIds } },
    data: { idGroup: group.id }
  });

  console.log(`Vytvořena skupina ID ${group.id} s ${groupRequests.length} requesty (Lokace: ${idLocation}).`);
  return group.id;
}

/**
 * Přidá requesty do již existující skupiny.
 */
async function addRequestsToGroup(groupRequests, groupId) {
  const requestIds = groupRequests.map(r => r.id);
  await prisma.request.updateMany({
    where: { id: { in: requestIds } },
    data: { idGroup: groupId }
  });
  console.log(`Přidáno ${groupRequests.length} requestů do existující skupiny ID ${groupId}.`);
}