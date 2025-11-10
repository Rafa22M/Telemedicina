const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Consulta = sequelize.define('Consulta', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  paciente_id: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'usuarios',
      key: 'id'
    }
  },
  medico_id: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'usuarios',
      key: 'id'
    },
    comment: 'Médico asignado a la consulta'
  },
  motivo: {
    type: DataTypes.TEXT,
    allowNull: false,
    validate: {
      notEmpty: { msg: 'El motivo de consulta es requerido' }
    }
  },
  sintomas: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Descripción detallada de síntomas'
  },
  diagnostico: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Diagnóstico médico (solo médicos)'
  },
  tratamiento: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Tratamiento recomendado'
  },
  estado: {
    type: DataTypes.ENUM('pendiente', 'en_proceso', 'completada', 'cancelada'),
    defaultValue: 'pendiente',
    allowNull: false
  },
  prioridad: {
    type: DataTypes.ENUM('baja', 'media', 'alta', 'urgente'),
    defaultValue: 'media'
  },
  fecha_consulta: {
    type: DataTypes.DATE,
    allowNull: true,
    comment: 'Fecha programada para la consulta'
  },
  fecha_atencion: {
    type: DataTypes.DATE,
    allowNull: true,
    comment: 'Fecha en que fue atendida'
  },
  notas_medicas: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Notas adicionales del médico'
  },
  tipo_consulta: {
    type: DataTypes.ENUM('primera_vez', 'seguimiento', 'urgencia'),
    defaultValue: 'primera_vez'
  }
}, {
  tableName: 'consultas',
  indexes: [
    { fields: ['paciente_id'] },
    { fields: ['medico_id'] },
    { fields: ['estado'] },
    { fields: ['fecha_consulta'] }
  ]
});

module.exports = Consulta;