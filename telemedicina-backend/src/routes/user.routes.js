const express = require('express');
const router = express.Router();
const {
  obtenerUsuarios,
  obtenerUsuarioPorId,
  actualizarUsuario,
  eliminarUsuario,
  obtenerMedicos
} = require('../controllers/user.controller');
const { verificarToken, verificarRol } = require('../middleware/auth.middleware');

// Todas las rutas requieren autenticación
router.use(verificarToken);

// Rutas de usuarios
router.get('/', verificarRol('admin'), obtenerUsuarios);
router.get('/medicos', obtenerMedicos);
router.get('/:id', obtenerUsuarioPorId);
router.put('/:id', actualizarUsuario);
router.delete('/:id', verificarRol('admin'), eliminarUsuario);

module.exports = router;