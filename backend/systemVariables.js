/**
 * Systémové proměnné pro aplikaci
 */

// Časový limit pro vytváření a mazání requestů
export const REQUEST_DEADLINE_HOUR = 17;
export const REQUEST_DEADLINE_MINUTE = 0;

// Časový limit pro uzavření hlasování hospody
export const PUB_VOTING_DEADLINE_HOUR = 17;
export const PUB_VOTING_DEADLINE_MINUTE = 30;

// Časové okno pro zapsání času příchodu (v hodinách od deadline od na hlasování hospody)
export const ARRIVAL_TIME_WINDOW_HOURS = 2;

// Povolená doména e-mailu pro registraci
export const VSE_EMAIL_DOMAIN = '@vse.cz';

// Povolené hodnoty preferovaného jazyka v requestech
// 1 = čeština, 2 = angličtina
export const ALLOWED_PREFERRED_LANGUAGES = [1, 2];



