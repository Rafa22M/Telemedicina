const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const ContenidoEducativo = sequelize.define('ContenidoEducativo', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  titulo: {
    type: DataTypes.STRING(200),
    allowNull: false,
    validate: {
      notEmpty: { msg: 'El título es requerido' }
    }
  },
  descripcion: {
    type: DataTypes.TEXT,
    allowNull: false
  },
  contenido: {
    type: DataTypes.TEXT,
    allowNull: false,
    comment: 'Contenido educativo en formato HTML o Markdown'
  },
  categoria: {
    type: DataTypes.ENUM(
      'prevencion',
      'nutricion',
      'higiene',
      'enfermedades_comunes',
      'salud_materno_infantil',
      'primeros_auxilios',
      'salud_mental',
      'medicamentos',
      'otro'
    ),
    defaultValue: 'otro',
    allowNull: false
  },
  idioma: {
    type: DataTypes.STRING(50),
    defaultValue: 'español',
    comment: 'Idioma del contenido: español, wayuunaiki, etc.'
  },
  tipo_contenido: {
    type: DataTypes.ENUM('texto', 'video', 'audio', 'infografia', 'mixto'),
    defaultValue: 'texto'
  },
  url_multimedia: {
    type: DataTypes.STRING(500),
    allowNull: true,
    comment: 'URL de video, audio o imagen si aplica'
  },
  autor_id: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'usuarios',
      key: 'id'
    },
    comment: 'Médico o admin que creó el contenido'
  },
  publicado: {
    type: DataTypes.BOOLEAN,
    defaultValue: false,
    comment: 'Si está disponible para visualización pública'
  },
  vistas: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
    comment: 'Contador de visualizaciones'
  },
  tags: {
    type: DataTypes.ARRAY(DataTypes.STRING),
    defaultValue: [],
    comment: 'Etiquetas para búsqueda'
  },
  dificultad: {
    type: DataTypes.ENUM('basico', 'intermedio', 'avanzado'),
    defaultValue: 'basico'
  }
}, {
  tableName: 'contenido_educativo',
  indexes: [
    { fields: ['categoria'] },
    { fields: ['idioma'] },
    { fields: ['publicado'] },
    { fields: ['autor_id'] }
  ]
});

module.exports = ContenidoEducativo;