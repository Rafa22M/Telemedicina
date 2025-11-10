const express = require('express');
const router = express.Router();
const {
  crearContenido,
  obtenerContenidos,
  obtenerContenidoPorId,
  actualizarContenido,
  eliminarContenido,
  obtenerCategorias
} = require('../controllers/contenido.controller');
const { verificarToken, verificarRol } = require('../middleware/auth.middleware');

// Todas las rutas requieren autenticación
router.use(verificarToken);

// Rutas de contenido educativo
router.get('/categorias', obtenerCategorias);
router.post('/', verificarRol('medico', 'admin'), crearContenido);
router.get('/', obtenerContenidos);
router.get('/:id', obtenerContenidoPorId);
router.put('/:id', verificarRol('medico', 'admin'), actualizarContenido);
router.delete('/:id', verificarRol('medico', 'admin'), eliminarContenido);

module.exports = router;