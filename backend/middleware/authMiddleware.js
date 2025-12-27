import jwt from 'jsonwebtoken';

/**
 * Middleware pro ověřování JWT tokenu.
 * Čte token z Authorization headeru a ověřuje ho pomocí JWT_SECRET.
 * Pokud je token platný, přidá req.user = { email: decoded.email } do requestu.
 * Pokud token chybí nebo je neplatný, vrátí 401 Unauthorized.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 * @param {Function} next - Express next middleware funkce
 */
export const authenticateToken = (req, res, next) => {
  // 1. Získá Authorization header
  const authHeader = req.headers['authorization'];
  
  // 2. Extrahuje token z "Bearer <token>" formátu
  // Pokud header neexistuje nebo nezačíná "Bearer ", token bude null
  const token = authHeader && authHeader.split(' ')[1];

  // 3. Pokud token chybí, vrátí 401
  if (!token) {
    return res.status(401).json({ error: 'Přístup zamítnut. Token chybí.' });
  }

  try {
    // 4. Ověří token pomocí JWT_SECRET z .env
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // 5. Přidá email uživatele do requestu pro použití v controlleru
    req.user = { email: decoded.email };
    
    // 6. Pokračuje na další middleware/controller
    next();
  } catch (error) {
    // 7. Pokud token je neplatný nebo vypršel, vrátí 401
    // jwt.verify() vyhodí error pokud:
    // - token je neplatný (špatný podpis)
    // - token vypršel (expired)
    // - token má špatný formát
    return res.status(401).json({ error: 'Neplatný nebo vypršený token.' });
  }
};

