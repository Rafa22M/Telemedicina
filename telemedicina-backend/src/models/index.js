const User = require('./User');
const Consulta = require('./Consulta');
const ContenidoEducativo = require('./ContenidoEducativo');

// Definir relaciones entre modelos

// Usuario - Consultas (como paciente)
User.hasMany(Consulta, {
  foreignKey: 'paciente_id',
  as: 'consultasPaciente'
});
Consulta.belongsTo(User, {
  foreignKey: 'paciente_id',
  as: 'paciente'
});

// Usuario - Consultas (como médico)
User.hasMany(Consulta, {
  foreignKey: 'medico_id',
  as: 'consultasMedico'
});
Consulta.belongsTo(User, {
  foreignKey: 'medico_id',
  as: 'medico'
});

// Usuario - Contenido Educativo (como autor)
User.hasMany(ContenidoEducativo, {
  foreignKey: 'autor_id',
  as: 'contenidosCreados'
});
ContenidoEducativo.belongsTo(User, {
  foreignKey: 'autor_id',
  as: 'autor'
});

module.exports = {
  User,
  Consulta,
  ContenidoEducativo
};