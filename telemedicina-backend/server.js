const app = require('./src/app');
const { testConnection, syncDatabase } = require('./src/config/database');
require('dotenv').config();

const PORT = process.env.PORT || 3000;

// Función para iniciar el servidor
const iniciarServidor = async () => {
  try {
    // Probar conexión a la base de datos
    console.log('🔄 Probando conexión a la base de datos...');
    const conectado = await testConnection();

    if (!conectado) {
      console.error('❌ No se pudo conectar a la base de datos');
      process.exit(1);
    }

    // Sincronizar modelos (solo en desarrollo)
    if (process.env.NODE_ENV === 'development') {
      console.log('🔄 Sincronizando modelos con la base de datos...');
      await syncDatabase(false); // false = no eliminar datos existentes
    }

    // Iniciar servidor
    app.listen(PORT, () => {
      console.log('\n========================================');
      console.log(`✅ Servidor corriendo en puerto ${PORT}`);
      console.log(`🌍 Entorno: ${process.env.NODE_ENV || 'development'}`);
      console.log(`📡 API: http://localhost:${PORT}/api`);
      console.log(`💚 Health: http://localhost:${PORT}/health`);
      console.log('========================================\n');
    });
  } catch (error) {
    console.error('❌ Error al iniciar el servidor:', error);
    process.exit(1);
  }
};

// Iniciar servidor
iniciarServidor();

// Manejo de señales de terminación
process.on('SIGTERM', () => {
  console.log('👋 SIGTERM recibido. Cerrando servidor...');
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('\n👋 SIGINT recibido. Cerrando servidor...');
  process.exit(0);
}); 
