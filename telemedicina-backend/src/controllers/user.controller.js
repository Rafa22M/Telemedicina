const { User } = require('../models');
const { Op } = require('sequelize');

// Obtener todos los usuarios (con filtros)
const obtenerUsuarios = async (req, res) => {
  try {
    const { rol, activo, comunidad, page = 1, limit = 10 } = req.query;

    // Construir filtros
    const where = {};
    if (rol) where.rol = rol;
    if (activo !== undefined) where.activo = activo === 'true';
    if (comunidad) where.comunidad = { [Op.iLike]: `%${comunidad}%` };

    // Paginación
    const offset = (page - 1) * limit;

    const { count, rows } = await User.findAndCountAll({
      where,
      limit: parseInt(limit),
      offset,
      order: [['created_at', 'DESC']]
    });

    res.status(200).json({
      success: true,
      data: {
        usuarios: rows,
        total: count,
        page: parseInt(page),
        totalPages: Math.ceil(count / limit)
      }
    });
  } catch (error) {
    console.error('Error al obtener usuarios:', error);
    res.status(500).json({
      success: false,
      message: 'Error al obtener usuarios',
      error: error.message
    });
  }
};

// Obtener usuario por ID
const obtenerUsuarioPorId = async (req, res) => {
  try {
    const { id } = req.params;

    const usuario = await User.findByPk(id);

    if (!usuario) {
      return res.status(404).json({
        success: false,
        message: 'Usuario no encontrado'
      });
    }

    res.status(200).json({
      success: true,
      data: usuario
    });
  } catch (error) {
    console.error('Error al obtener usuario:', error);
    res.status(500).json({
      success: false,
      message: 'Error al obtener usuario',
      error: error.message
    });
  }
};

// Actualizar usuario
const actualizarUsuario = async (req, res) => {
  try {
    const { id } = req.params;
    const {
      nombre,
      apellido,
      telefono,
      comunidad,
      idioma,
      fecha_nacimiento,
      genero
    } = req.body;

    const usuario = await User.findByPk(id);

    if (!usuario) {
      return res.status(404).json({
        success: false,
        message: 'Usuario no encontrado'
      });
    }

    // Verificar permisos: solo admin o el mismo usuario
    if (req.usuario.rol !== 'admin' && req.usuario.id !== id) {
      return res.status(403).json({
        success: false,
        message: 'No tiene permisos para actualizar este usuario'
      });
    }

    // Actualizar campos permitidos
    await usuario.update({
      nombre: nombre || usuario.nombre,
      apellido: apellido || usuario.apellido,
      telefono: telefono || usuario.telefono,
      comunidad: comunidad || usuario.comunidad,
      idioma: idioma || usuario.idioma,
      fecha_nacimiento: fecha_nacimiento || usuario.fecha_nacimiento,
      genero: genero || usuario.genero
    });

    res.status(200).json({
      success: true,
      message: 'Usuario actualizado exitosamente',
      data: usuario
    });
  } catch (error) {
    console.error('Error al actualizar usuario:', error);
    res.status(500).json({
      success: false,
      message: 'Error al actualizar usuario',
      error: error.message
    });
  }
};

// Eliminar usuario (desactivar)
const eliminarUsuario = async (req, res) => {
  try {
    const { id } = req.params;

    const usuario = await User.findByPk(id);

    if (!usuario) {
      return res.status(404).json({
        success: false,
        message: 'Usuario no encontrado'
      });
    }

    // Solo admin puede eliminar
    if (req.usuario.rol !== 'admin') {
      return res.status(403).json({
        success: false,
        message: 'No tiene permisos para eliminar usuarios'
      });
    }

    // Desactivar en lugar de eliminar
    await usuario.update({ activo: false });

    res.status(200).json({
      success: true,
      message: 'Usuario desactivado exitosamente'
    });
  } catch (error) {
    console.error('Error al eliminar usuario:', error);
    res.status(500).json({
      success: false,
      message: 'Error al eliminar usuario',
      error: error.message
    });
  }
};

// Obtener médicos disponibles
const obtenerMedicos = async (req, res) => {
  try {
    const medicos = await User.findAll({
      where: {
        rol: 'medico',
        activo: true
      },
      attributes: ['id', 'nombre', 'apellido', 'email', 'telefono'],
      order: [['nombre', 'ASC']]
    });

    res.status(200).json({
      success: true,
      data: medicos
    });
  } catch (error) {
    console.error('Error al obtener médicos:', error);
    res.status(500).json({
      success: false,
      message: 'Error al obtener médicos',
      error: error.message
    });
  }
};

module.exports = {
  obtenerUsuarios,
  obtenerUsuarioPorId,
  actualizarUsuario,
  eliminarUsuario,
  obtenerMedicos
};