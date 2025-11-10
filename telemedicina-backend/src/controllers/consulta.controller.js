const { Consulta, User } = require('../models');
const { Op } = require('sequelize');

// Crear nueva consulta
const crearConsulta = async (req, res) => {
  try {
    const {
      motivo,
      sintomas,
      prioridad,
      tipo_consulta,
      fecha_consulta
    } = req.body;

    // Validar campos requeridos
    if (!motivo) {
      return res.status(400).json({
        success: false,
        message: 'El motivo de consulta es requerido'
      });
    }

    // Crear consulta
    const consulta = await Consulta.create({
      paciente_id: req.usuario.id,
      motivo,
      sintomas,
      prioridad: prioridad || 'media',
      tipo_consulta: tipo_consulta || 'primera_vez',
      fecha_consulta: fecha_consulta || new Date(),
      estado: 'pendiente'
    });

    // Obtener consulta con datos del paciente
    const consultaCompleta = await Consulta.findByPk(consulta.id, {
      include: [
        { model: User, as: 'paciente', attributes: ['id', 'nombre', 'apellido', 'email', 'telefono'] }
      ]
    });

    res.status(201).json({
      success: true,
      message: 'Consulta creada exitosamente',
      data: consultaCompleta
    });
  } catch (error) {
    console.error('Error al crear consulta:', error);
    res.status(500).json({
      success: false,
      message: 'Error al crear consulta',
      error: error.message
    });
  }
};

// Obtener todas las consultas (con filtros y paginación)
const obtenerConsultas = async (req, res) => {
  try {
    const {
      estado,
      prioridad,
      paciente_id,
      medico_id,
      page = 1,
      limit = 10
    } = req.query;

    // Construir filtros
    const where = {};
    
    if (estado) where.estado = estado;
    if (prioridad) where.prioridad = prioridad;
    
    // Si es paciente, solo ver sus consultas
    if (req.usuario.rol === 'paciente') {
      where.paciente_id = req.usuario.id;
    }
    // Si es médico, ver sus consultas asignadas
    else if (req.usuario.rol === 'medico') {
      where.medico_id = req.usuario.id;
    }
    // Admin puede filtrar por paciente o médico
    else {
      if (paciente_id) where.paciente_id = paciente_id;
      if (medico_id) where.medico_id = medico_id;
    }

    // Paginación
    const offset = (page - 1) * limit;

    const { count, rows } = await Consulta.findAndCountAll({
      where,
      include: [
        {
          model: User,
          as: 'paciente',
          attributes: ['id', 'nombre', 'apellido', 'email', 'telefono', 'comunidad']
        },
        {
          model: User,
          as: 'medico',
          attributes: ['id', 'nombre', 'apellido', 'email', 'telefono']
        }
      ],
      limit: parseInt(limit),
      offset,
      order: [['created_at', 'DESC']]
    });

    res.status(200).json({
      success: true,
      data: {
        consultas: rows,
        total: count,
        page: parseInt(page),
        totalPages: Math.ceil(count / limit)
      }
    });
  } catch (error) {
    console.error('Error al obtener consultas:', error);
    res.status(500).json({
      success: false,
      message: 'Error al obtener consultas',
      error: error.message
    });
  }
};

// Obtener consulta por ID
const obtenerConsultaPorId = async (req, res) => {
  try {
    const { id } = req.params;

    const consulta = await Consulta.findByPk(id, {
      include: [
        {
          model: User,
          as: 'paciente',
          attributes: ['id', 'nombre', 'apellido', 'email', 'telefono', 'comunidad']
        },
        {
          model: User,
          as: 'medico',
          attributes: ['id', 'nombre', 'apellido', 'email', 'telefono']
        }
      ]
    });

    if (!consulta) {
      return res.status(404).json({
        success: false,
        message: 'Consulta no encontrada'
      });
    }

    // Verificar permisos
    const esPropia = consulta.paciente_id === req.usuario.id;
    const esAsignada = consulta.medico_id === req.usuario.id;
    const esAdmin = req.usuario.rol === 'admin';

    if (!esPropia && !esAsignada && !esAdmin) {
      return res.status(403).json({
        success: false,
        message: 'No tiene permisos para ver esta consulta'
      });
    }

    res.status(200).json({
      success: true,
      data: consulta
    });
  } catch (error) {
    console.error('Error al obtener consulta:', error);
    res.status(500).json({
      success: false,
      message: 'Error al obtener consulta',
      error: error.message
    });
  }
};

// Actualizar consulta
const actualizarConsulta = async (req, res) => {
  try {
    const { id } = req.params;
    const {
      medico_id,
      diagnostico,
      tratamiento,
      estado,
      notas_medicas,
      fecha_atencion
    } = req.body;

    const consulta = await Consulta.findByPk(id);

    if (!consulta) {
      return res.status(404).json({
        success: false,
        message: 'Consulta no encontrada'
      });
    }

    // Solo médicos y admin pueden actualizar
    if (req.usuario.rol === 'paciente') {
      return res.status(403).json({
        success: false,
        message: 'Los pacientes no pueden actualizar consultas'
      });
    }

    // Si es médico, solo puede actualizar sus consultas asignadas
    if (req.usuario.rol === 'medico' && consulta.medico_id !== req.usuario.id) {
      // Permitir asignarse la consulta si no tiene médico
      if (!consulta.medico_id && medico_id === req.usuario.id) {
        // OK - asignándose la consulta
      } else {
        return res.status(403).json({
          success: false,
          message: 'No tiene permisos para actualizar esta consulta'
        });
      }
    }

    // Actualizar campos
    const datosActualizados = {};
    if (medico_id) datosActualizados.medico_id = medico_id;
    if (diagnostico) datosActualizados.diagnostico = diagnostico;
    if (tratamiento) datosActualizados.tratamiento = tratamiento;
    if (estado) datosActualizados.estado = estado;
    if (notas_medicas) datosActualizados.notas_medicas = notas_medicas;
    if (fecha_atencion) datosActualizados.fecha_atencion = fecha_atencion;

    // Si se cambia a "en_proceso" y no tiene fecha de atención, agregarla
    if (estado === 'en_proceso' && !consulta.fecha_atencion) {
      datosActualizados.fecha_atencion = new Date();
    }

    await consulta.update(datosActualizados);

    // Obtener consulta actualizada con relaciones
    const consultaActualizada = await Consulta.findByPk(id, {
      include: [
        { model: User, as: 'paciente', attributes: ['id', 'nombre', 'apellido'] },
        { model: User, as: 'medico', attributes: ['id', 'nombre', 'apellido'] }
      ]
    });

    res.status(200).json({
      success: true,
      message: 'Consulta actualizada exitosamente',
      data: consultaActualizada
    });
  } catch (error) {
    console.error('Error al actualizar consulta:', error);
    res.status(500).json({
      success: false,
      message: 'Error al actualizar consulta',
      error: error.message
    });
  }
};

// Eliminar consulta
const eliminarConsulta = async (req, res) => {
  try {
    const { id } = req.params;

    const consulta = await Consulta.findByPk(id);

    if (!consulta) {
      return res.status(404).json({
        success: false,
        message: 'Consulta no encontrada'
      });
    }

    // Solo admin o el paciente pueden eliminar
    if (req.usuario.rol !== 'admin' && consulta.paciente_id !== req.usuario.id) {
      return res.status(403).json({
        success: false,
        message: 'No tiene permisos para eliminar esta consulta'
      });
    }

    await consulta.destroy();

    res.status(200).json({
      success: true,
      message: 'Consulta eliminada exitosamente'
    });
  } catch (error) {
    console.error('Error al eliminar consulta:', error);
    res.status(500).json({
      success: false,
      message: 'Error al eliminar consulta',
      error: error.message
    });
  }
};

module.exports = {
  crearConsulta,
  obtenerConsultas,
  obtenerConsultaPorId,
  actualizarConsulta,
  eliminarConsulta
};