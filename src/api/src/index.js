const express = require('express');
const cors = require('cors');
const swaggerUi = require('swagger-ui-express');
const swaggerDocument = require('./swagger/openapi.json');

// Rotas
const authRoutes = require('./routes/auth.routes');
const vehiclesRoutes = require('./routes/vehicles.routes');
const serviceTypesRoutes = require('./routes/service-types.routes');
const serviceRecordsRoutes = require('./routes/service-records.routes');
const mechanicsRoutes = require('./routes/mechanics.routes');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Log de todos os pedidos recebidos
app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.originalUrl}`);
  next();
});

// Documentação OpenAPI 3.0
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerDocument));

// Rotas da API
app.use('/api/auth', authRoutes);
app.use('/api/vehicles', vehiclesRoutes);
app.use('/api/service-types', serviceTypesRoutes);
app.use('/api/service-records', serviceRecordsRoutes);
app.use('/api/mechanics', mechanicsRoutes);

// Rota raiz
app.get('/', (req, res) => {
  res.json({
    message: 'Car Maintenance API',
    version: '1.0.0',
    documentation: '/api-docs',
    endpoints: {
      auth: '/api/auth',
      vehicles: '/api/vehicles',
      serviceTypes: '/api/service-types',
      serviceRecords: '/api/service-records',
      mechanics: '/api/mechanics'
    }
  });
});

// Tratamento de rotas não encontradas
app.use((req, res) => {
  res.status(404).json({ error: 'Rota não encontrada' });
});

// Tratamento de erros
app.use((err, req, res, next) => {
  console.error('Erro não tratado:', err);
  res.status(500).json({ error: 'Erro interno do servidor' });
});

// Iniciar servidor
app.listen(PORT, '0.0.0.0', () => {
  console.log(`========================================`);
  console.log(`  Car Maintenance API`);
  console.log(`  Servidor a correr na porta ${PORT}`);
  console.log(`  Documentação: http://localhost:${PORT}/api-docs`);
  console.log(`========================================`);
});
