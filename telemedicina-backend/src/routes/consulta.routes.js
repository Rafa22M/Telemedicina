const express = require('express');
const router = express.Router();
const {
  crearConsulta,
  obtenerConsultas,
  obtenerConsultaPorId,
  actualizarConsulta,
  eliminarConsulta
} = require('../controllers/consulta.controller');
const { verificarToken } = require('../middleware/auth.middleware');

// Todas las rutas requieren autenticación
router.use(verificarToken);

// Rutas de consultas
router.post('/', crearConsulta);
router.get('/', obtenerConsultas);
router.get('/:id', obtenerConsultaPorId);
router.put('/:id', actualizarConsulta);
router.delete('/:id', eliminarConsulta);

module.exports = router;