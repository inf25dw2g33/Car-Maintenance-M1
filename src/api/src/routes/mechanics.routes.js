const express = require('express');
const pool = require('../config/db');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Todas as rotas requerem autenticação
router.use(authenticateToken);

// GET /api/mechanics - Listar todos os mecânicos
router.get('/', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM mechanics ORDER BY id');
    res.json(rows);
  } catch (error) {
    console.error('Erro ao listar mecânicos:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// GET /api/mechanics/:id - Obter mecânico por ID
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM mechanics WHERE id = ?', [req.params.id]);

    if (rows.length === 0) {
      return res.status(404).json({ error: 'Mecânico não encontrado' });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error('Erro ao obter mecânico:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// POST /api/mechanics - Criar novo mecânico
router.post('/', async (req, res) => {
  try {
    const { name, specialization, phone, email } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Nome é obrigatório' });
    }

    const [result] = await pool.query(
      'INSERT INTO mechanics (name, specialization, phone, email) VALUES (?, ?, ?, ?)',
      [name, specialization || null, phone || null, email || null]
    );

    const [newMechanic] = await pool.query('SELECT * FROM mechanics WHERE id = ?', [result.insertId]);
    res.status(201).json(newMechanic[0]);
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'Email já registado' });
    }
    console.error('Erro ao criar mecânico:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// PUT /api/mechanics/:id - Atualizar mecânico
router.put('/:id', async (req, res) => {
  try {
    const { name, specialization, phone, email } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Nome é obrigatório' });
    }

    const [existing] = await pool.query('SELECT * FROM mechanics WHERE id = ?', [req.params.id]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'Mecânico não encontrado' });
    }

    await pool.query(
      'UPDATE mechanics SET name = ?, specialization = ?, phone = ?, email = ? WHERE id = ?',
      [name, specialization || null, phone || null, email || null, req.params.id]
    );

    const [updated] = await pool.query('SELECT * FROM mechanics WHERE id = ?', [req.params.id]);
    res.json(updated[0]);
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'Email já registado' });
    }
    console.error('Erro ao atualizar mecânico:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

// DELETE /api/mechanics/:id - Eliminar mecânico
router.delete('/:id', async (req, res) => {
  try {
    const [existing] = await pool.query('SELECT * FROM mechanics WHERE id = ?', [req.params.id]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'Mecânico não encontrado' });
    }

    await pool.query('DELETE FROM mechanics WHERE id = ?', [req.params.id]);
    res.json({ message: 'Mecânico eliminado com sucesso' });
  } catch (error) {
    console.error('Erro ao eliminar mecânico:', error);
    res.status(500).json({ error: 'Erro interno do servidor' });
  }
});

module.exports = router;
