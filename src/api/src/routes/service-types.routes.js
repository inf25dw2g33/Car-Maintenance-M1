const express = require('express');
const pool = require('../config/db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Todas as rotas requerem autenticação
router.use(authenticateToken);

// GET /api/service-types - Listar todos os tipos de serviço
router.get('/', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM service_types ORDER BY id');
    res.json(rows);
  } catch (error) {
    console.error('Erro ao listar tipos de serviço:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// GET /api/service-types/:id - Obter tipo de serviço por ID
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM service_types WHERE id = ?', [req.params.id]);

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Tipo de serviço não encontrado' });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error('Erro ao obter tipo de serviço:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// POST /api/service-types - Criar novo tipo de serviço
router.post('/', async (req, res) => {
  try {
    const { name, description } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Nome é obrigatório' });
    }

    const [result] = await pool.query(
      'INSERT INTO service_types (name, description) VALUES (?, ?)',
      [name, description || null]
    );

    const [newType] = await pool.query('SELECT * FROM service_types WHERE id = ?', [result.insertId]);
    res.status(201).json(newType[0]);
  } catch (error) {
    console.error('Erro ao criar tipo de serviço:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// PUT /api/service-types/:id - Atualizar tipo de serviço
router.put('/:id', async (req, res) => {
  try {
    const { name, description } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Nome é obrigatório' });
    }

    const [existing] = await pool.query('SELECT * FROM service_types WHERE id = ?', [req.params.id]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'Tipo de serviço não encontrado' });
    }

    await pool.query(
      'UPDATE service_types SET name = ?, description = ? WHERE id = ?',
      [name, description || null, req.params.id]
    );

    const [updated] = await pool.query('SELECT * FROM service_types WHERE id = ?', [req.params.id]);
    res.json(updated[0]);
  } catch (error) {
    console.error('Erro ao atualizar tipo de serviço:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// DELETE /api/service-types/:id - Eliminar tipo de serviço
router.delete('/:id', async (req, res) => {
  try {
    const [existing] = await pool.query('SELECT * FROM service_types WHERE id = ?', [req.params.id]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'Tipo de serviço não encontrado' });
    }

    await pool.query('DELETE FROM service_types WHERE id = ?', [req.params.id]);
    res.json({ message: 'Tipo de serviço eliminado com sucesso' });
  } catch (error) {
    console.error('Erro ao eliminar tipo de serviço:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

module.exports = router;
