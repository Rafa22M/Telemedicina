const { ContenidoEducativo, User } = require('../models');
const { Op } = require('sequelize');

// Crear contenido educativo
const crearContenido = async (req, res) => {
  try {
    const {
      titulo,
      descripcion,
      contenido,
      categoria,
      idioma,
      tipo_contenido,
      url_multimedia,
      tags,
      dificultad
    } = req.body;

    // Validar campos requeridos
    if (!titulo || !descripcion || !contenido) {
      return res.status(400).json({
        success: false,
        message: 'Título, descripción y contenido son requeridos'
      });
    }

    // Solo médicos y admin pueden crear contenido
    if (req.usuario.rol === 'paciente') {
      return res.status(403).json({
        success: false,
        message: 'No tiene permisos para crear contenido educativo'
      });
    }

    const nuevoContenido = await ContenidoEducativo.create({
      titulo,
      descripcion,
      contenido,
      categoria: categoria || 'otro',
      idioma: idioma || 'español',
      tipo_contenido: tipo_contenido || 'texto',
      url_multimedia,
      autor_id: req.usuario.id,
      tags: tags || [],
      dificultad: dificultad || 'basico',
      publicado: false
    });

    res.status(201).json({
      success: true,
      message: 'Contenido educativo creado exitosamente',
      data: nuevoContenido
    });
  } catch (error) {
    console.error('Error al crear contenido:', error);
    res.status(500).json({
      success: false,
      message: 'Error al crear contenido educativo',
      error: error.message
    });
  }
};

// Obtener todos los contenidos (con filtros)
const obtenerContenidos = async (req, res) => {
  try {
    const {
      categoria,
      idioma,
      tipo_contenido,
      publicado,
      buscar,
      page = 1,
      limit = 10
    } = req.query;

    // Construir filtros
    const where = {};

    if (categoria) where.categoria = categoria;
    if (idioma) where.idioma = idioma;
    if (tipo_contenido) where.tipo_contenido = tipo_contenido;
    
    // Los pacientes solo ven contenido publicado
    if (req.usuario.rol === 'paciente') {
      where.publicado = true;
    } else if (publicado !== undefined) {
      where.publicado = publicado === 'true';
    }

    // Búsqueda por texto
    if (buscar) {
      where[Op.or] = [
        { titulo: { [Op.iLike]: `%${buscar}%` } },
        { descripcion: { [Op.iLike]: `%${buscar}%` } },
        { tags: { [Op.contains]: [buscar] } }
      ];
    }

    // Paginación
    const offset = (page - 1) * limit;

    const { count, rows } = await ContenidoEducativo.findAndCountAll({
      where,
      include: [
        {
          model: User,
          as: 'autor',
          attributes: ['id', 'nombre', 'apellido']
        }
      ],
      limit: parseInt(limit),
      offset,
      order: [['created_at', 'DESC']]
    });

    res.status(200).json({
      success: true,
      data: {
        contenidos: rows,
        total: count,
        page: parseInt(page),
        totalPages: Math.ceil(count / limit)
      }
    });
  } catch (error) {
    console.error('Error al obtener contenidos:', error);
    res.status(500).json({
      success: false,
      message: 'Error al obtener contenidos educativos',
      error: error.message
    });
  }
};

// Obtener contenido por ID
const obtenerContenidoPorId = async (req, res) => {
  try {
    const { id } = req.params;

    const contenido = await ContenidoEducativo.findByPk(id, {
      include: [
        {
          model: User,
          as: 'autor',
          attributes: ['id', 'nombre', 'apellido']
        }
      ]
    });

    if (!contenido) {
      return res.status(404).json({
        success: false,
        message: 'Contenido no encontrado'
      });
    }

    // Pacientes solo pueden ver contenido publicado
    if (req.usuario.rol === 'paciente' && !contenido.publicado) {
      return res.status(403).json({
        success: false,
        message: 'Este contenido no está disponible'
      });
    }

    // Incrementar contador de vistas
    await contenido.increment('vistas');

    res.status(200).json({
      success: true,
      data: contenido
    });
  } catch (error) {
    console.error('Error al obtener contenido:', error);
    res.status(500).json({
      success: false,
      message: 'Error al obtener contenido',
      error: error.message
    });
  }
};

// Actualizar contenido
const actualizarContenido = async (req, res) => {
  try {
    const { id } = req.params;
    const {
      titulo,
      descripcion,
      contenido,
      categoria,
      idioma,
      tipo_contenido,
      url_multimedia,
      publicado,
      tags,
      dificultad
    } = req.body;

    const contenidoEducativo = await ContenidoEducativo.findByPk(id);

    if (!contenidoEducativo) {
      return res.status(404).json({
        success: false,
        message: 'Contenido no encontrado'
      });
    }

    // Verificar permisos: solo admin o el autor
    if (req.usuario.rol !== 'admin' && contenidoEducativo.autor_id !== req.usuario.id) {
      return res.status(403).json({
        success: false,
        message: 'No tiene permisos para actualizar este contenido'
      });
    }

    // Actualizar campos
    await contenidoEducativo.update({
      titulo: titulo || contenidoEducativo.titulo,
      descripcion: descripcion || contenidoEducativo.descripcion,
      contenido: contenido || contenidoEducativo.contenido,
      categoria: categoria || contenidoEducativo.categoria,
      idioma: idioma || contenidoEducativo.idioma,
      tipo_contenido: tipo_contenido || contenidoEducativo.tipo_contenido,
      url_multimedia: url_multimedia !== undefined ? url_multimedia : contenidoEducativo.url_multimedia,
      publicado: publicado !== undefined ? publicado : contenidoEducativo.publicado,
      tags: tags || contenidoEducativo.tags,
      dificultad: dificultad || contenidoEducativo.dificultad
    });

    res.status(200).json({
      success: true,
      message: 'Contenido actualizado exitosamente',
      data: contenidoEducativo
    });
  } catch (error) {
    console.error('Error al actualizar contenido:', error);
    res.status(500).json({
      success: false,
      message: 'Error al actualizar contenido',
      error: error.message
    });
  }
};

// Eliminar contenido
const eliminarContenido = async (req, res) => {
  try {
    const { id } = req.params;

    const contenido = await ContenidoEducativo.findByPk(id);

    if (!contenido) {
      return res.status(404).json({
        success: false,
        message: 'Contenido no encontrado'
      });
    }

    // Solo admin o el autor pueden eliminar
    if (req.usuario.rol !== 'admin' && contenido.autor_id !== req.usuario.id) {
      return res.status(403).json({
        success: false,
        message: 'No tiene permisos para eliminar este contenido'
      });
    }

    await contenido.destroy();

    res.status(200).json({
      success: true,
      message: 'Contenido eliminado exitosamente'
    });
  } catch (error) {
    console.error('Error al eliminar contenido:', error);
    res.status(500).json({
      success: false,
      message: 'Error al eliminar contenido',
      error: error.message
    });
  }
};

// Obtener categorías disponibles
const obtenerCategorias = async (req, res) => {
  try {
    const categorias = [
      'prevencion',
      'nutricion',
      'higiene',
      'enfermedades_comunes',
      'salud_materno_infantil',
      'primeros_auxilios',
      'salud_mental',
      'medicamentos',
      'otro'
    ];

    res.status(200).json({
      success: true,
      data: categorias
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error al obtener categorías',
      error: error.message
    });
  }
};

module.exports = {
  crearContenido,
  obtenerContenidos,
  obtenerContenidoPorId,
  actualizarContenido,
  eliminarContenido,
  obtenerCategorias
};