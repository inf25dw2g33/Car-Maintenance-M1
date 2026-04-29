const express = require('express');
const pool = require('../config/db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Todas as rotas requerem autenticação
router.use(authenticateToken);

// GET /api/service-records - Listar registos de manutenção
router.get('/', async (req, res) => {
  try {
    let query, params;

    if (req.user.role === 'admin') {
      query = `SELECT sr.*, v.brand, v.model, v.license_plate, st.name as service_type_name
               FROM service_records sr
               JOIN vehicles v ON sr.vehicle_id = v.id
               JOIN service_types st ON sr.service_type_id = st.id
               ORDER BY sr.service_date DESC`;
      params = [];
    } else {
      // Utilizador normal só vê registos dos seus veículos
      query = `SELECT sr.*, v.brand, v.model, v.license_plate, st.name as service_type_name
               FROM service_records sr
               JOIN vehicles v ON sr.vehicle_id = v.id
               JOIN service_types st ON sr.service_type_id = st.id
               WHERE v.user_id = ?
               ORDER BY sr.service_date DESC`;
      params = [req.user.id];
    }

    const [rows] = await pool.query(query, params);
    res.json(rows);
  } catch (error) {
    console.error('Erro ao listar registos:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// GET /api/service-records/:id - Obter registo por ID
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT sr.*, v.brand, v.model, v.license_plate, v.user_id, st.name as service_type_name
       FROM service_records sr
       JOIN vehicles v ON sr.vehicle_id = v.id
       JOIN service_types st ON sr.service_type_id = st.id
       WHERE sr.id = ?`,
      [req.params.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Registo não encontrado' });
    }

    if (req.user.role !== 'admin' && rows[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'Sem permissão para aceder a este registo' });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error('Erro ao obter registo:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// POST /api/service-records - Criar novo registo de manutenção
router.post('/', async (req, res) => {
  try {
    const { vehicle_id, service_type_id, service_date, mileage_km, cost, notes } = req.body;

    if (!vehicle_id || !service_type_id || !service_date || !mileage_km || cost === undefined) {
      return res.status(400).json({ error: 'vehicle_id, service_type_id, service_date, mileage_km e cost são obrigatórios' });
    }

    // Verificar se o veículo pertence ao utilizador
    const [vehicle] = await pool.query('SELECT * FROM vehicles WHERE id = ?', [vehicle_id]);
    if (vehicle.length === 0) {
      return res.status(404).json({ error: 'Veículo não encontrado' });
    }

    if (req.user.role !== 'admin' && vehicle[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'Sem permissão para adicionar registos a este veículo' });
    }

    // Verificar se o tipo de serviço existe
    const [serviceType] = await pool.query('SELECT * FROM service_types WHERE id = ?', [service_type_id]);
    if (serviceType.length === 0) {
      return res.status(404).json({ error: 'Tipo de serviço não encontrado' });
    }

    const [result] = await pool.query(
      'INSERT INTO service_records (vehicle_id, service_type_id, service_date, mileage_km, cost, notes) VALUES (?, ?, ?, ?, ?, ?)',
      [vehicle_id, service_type_id, service_date, mileage_km, cost, notes || null]
    );

    const [newRecord] = await pool.query(
      `SELECT sr.*, v.brand, v.model, v.license_plate, st.name as service_type_name
       FROM service_records sr
       JOIN vehicles v ON sr.vehicle_id = v.id
       JOIN service_types st ON sr.service_type_id = st.id
       WHERE sr.id = ?`,
      [result.insertId]
    );

    res.status(201).json(newRecord[0]);
  } catch (error) {
    console.error('Erro ao criar registo:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// PUT /api/service-records/:id - Atualizar registo
router.put('/:id', async (req, res) => {
  try {
    const { vehicle_id, service_type_id, service_date, mileage_km, cost, notes } = req.body;

    if (!vehicle_id || !service_type_id || !service_date || !mileage_km || cost === undefined) {
      return res.status(400).json({ error: 'vehicle_id, service_type_id, service_date, mileage_km e cost são obrigatórios' });
    }

    // Verificar se o registo existe
    const [existing] = await pool.query(
      `SELECT sr.*, v.user_id FROM service_records sr
       JOIN vehicles v ON sr.vehicle_id = v.id
       WHERE sr.id = ?`,
      [req.params.id]
    );

    if (existing.length === 0) {
      return res.status(404).json({ error: 'Registo não encontrado' });
    }

    if (req.user.role !== 'admin' && existing[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'Sem permissão para alterar este registo' });
    }

    await pool.query(
      'UPDATE service_records SET vehicle_id = ?, service_type_id = ?, service_date = ?, mileage_km = ?, cost = ?, notes = ? WHERE id = ?',
      [vehicle_id, service_type_id, service_date, mileage_km, cost, notes || null, req.params.id]
    );

    const [updated] = await pool.query(
      `SELECT sr.*, v.brand, v.model, v.license_plate, st.name as service_type_name
       FROM service_records sr
       JOIN vehicles v ON sr.vehicle_id = v.id
       JOIN service_types st ON sr.service_type_id = st.id
       WHERE sr.id = ?`,
      [req.params.id]
    );

    res.json(updated[0]);
  } catch (error) {
    console.error('Erro ao atualizar registo:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// DELETE /api/service-records/:id - Eliminar registo
router.delete('/:id', async (req, res) => {
  try {
    const [existing] = await pool.query(
      `SELECT sr.*, v.user_id FROM service_records sr
       JOIN vehicles v ON sr.vehicle_id = v.id
       WHERE sr.id = ?`,
      [req.params.id]
    );

    if (existing.length === 0) {
      return res.status(404).json({ error: 'Registo não encontrado' });
    }

    if (req.user.role !== 'admin' && existing[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'Sem permissão para eliminar este registo' });
    }

    await pool.query('DELETE FROM service_records WHERE id = ?', [req.params.id]);
    res.json({ message: 'Registo eliminado com sucesso' });
  } catch (error) {
    console.error('Erro ao eliminar registo:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

module.exports = router;
