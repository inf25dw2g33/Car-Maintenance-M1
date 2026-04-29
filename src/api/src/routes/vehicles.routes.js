const express = require('express');
const pool = require('../config/db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Todas as rotas requerem autenticação
router.use(authenticateToken);

// GET /api/vehicles - Listar veículos do utilizador autenticado
router.get('/', async (req, res) => {
  try {
    let query, params;

    if (req.user.role === 'admin') {
      // Admin vê todos os veículos
      query = `SELECT v.*, u.name as owner_name
               FROM vehicles v
               JOIN users u ON v.user_id = u.id
               ORDER BY v.id`;
      params = [];
    } else {
      // Utilizador normal só vê os seus veículos
      query = `SELECT v.*, u.name as owner_name
               FROM vehicles v
               JOIN users u ON v.user_id = u.id
               WHERE v.user_id = ?
               ORDER BY v.id`;
      params = [req.user.id];
    }

    const [rows] = await pool.query(query, params);
    res.json(rows);
  } catch (error) {
    console.error('Erro ao listar veículos:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// GET /api/vehicles/:id - Obter veículo por ID
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT v.*, u.name as owner_name
       FROM vehicles v
       JOIN users u ON v.user_id = u.id
       WHERE v.id = ?`,
      [req.params.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Veículo não encontrado' });
    }

    // Verificar se o utilizador tem acesso
    if (req.user.role !== 'admin' && rows[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'Sem permissão para aceder a este veículo' });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error('Erro ao obter veículo:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// POST /api/vehicles - Criar novo veículo
router.post('/', async (req, res) => {
  try {
    const { brand, model, license_plate, year } = req.body;

    if (!brand || !model || !license_plate) {
      return res.status(400).json({ error: 'Marca, modelo e matrícula são obrigatórios' });
    }

    // O veículo é sempre associado ao utilizador autenticado
    const userId = req.user.id;

    const [result] = await pool.query(
      'INSERT INTO vehicles (user_id, brand, model, license_plate, year) VALUES (?, ?, ?, ?, ?)',
      [userId, brand, model, license_plate, year || null]
    );

    const [newVehicle] = await pool.query('SELECT * FROM vehicles WHERE id = ?', [result.insertId]);
    res.status(201).json(newVehicle[0]);
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'Matrícula já registada' });
    }
    console.error('Erro ao criar veículo:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// PUT /api/vehicles/:id - Atualizar veículo
router.put('/:id', async (req, res) => {
  try {
    const { brand, model, license_plate, year } = req.body;

    if (!brand || !model || !license_plate) {
      return res.status(400).json({ error: 'Marca, modelo e matrícula são obrigatórios' });
    }

    // Verificar se o veículo pertence ao utilizador
    const [existing] = await pool.query('SELECT * FROM vehicles WHERE id = ?', [req.params.id]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'Veículo não encontrado' });
    }

    if (req.user.role !== 'admin' && existing[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'Sem permissão para alterar este veículo' });
    }

    await pool.query(
      'UPDATE vehicles SET brand = ?, model = ?, license_plate = ?, year = ? WHERE id = ?',
      [brand, model, license_plate, year || null, req.params.id]
    );

    const [updated] = await pool.query('SELECT * FROM vehicles WHERE id = ?', [req.params.id]);
    res.json(updated[0]);
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'Matrícula já registada' });
    }
    console.error('Erro ao atualizar veículo:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// DELETE /api/vehicles/:id - Eliminar veículo
router.delete('/:id', async (req, res) => {
  try {
    const [existing] = await pool.query('SELECT * FROM vehicles WHERE id = ?', [req.params.id]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'Veículo não encontrado' });
    }

    if (req.user.role !== 'admin' && existing[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'Sem permissão para eliminar este veículo' });
    }

    await pool.query('DELETE FROM vehicles WHERE id = ?', [req.params.id]);
    res.json({ message: 'Veículo eliminado com sucesso' });
  } catch (error) {
    console.error('Erro ao eliminar veículo:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

module.exports = router;
