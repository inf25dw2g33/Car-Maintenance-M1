const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'car_maintenance_secret_key_2025';

// Middleware de autenticação - verifica o token JWT
function authenticateToken(req, res, next) {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({ error: 'Token de acesso não fornecido' });
  }

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'Token inválido ou expirado' });
    }

    req.user = user;

    // Requisito 7: Apresentar na consola o detalhe do utilizador autenticado
    console.log(`[${new Date().toISOString()}] Utilizador autenticado: ID=${user.id}, Email=${user.email}, Role=${user.role} | ${req.method} ${req.originalUrl}`);

    next();
  });
}

// Middleware de autorização - verifica se o utilizador tem o role necessário
function authorizeRole(...roles) {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ error: 'Sem permissão para aceder a este recurso' });
    }
    next();
  };
}

// Gerar token JWT (OAuth 2.0 style - access token)
function generateToken(user) {
  return jwt.sign(
    { id: user.id, email: user.email, name: user.name, role: user.role },
    JWT_SECRET,
    { expiresIn: '24h' }
  );
}

module.exports = { authenticateToken, authorizeRole, generateToken, JWT_SECRET };
