const { sequelize, testConnection, syncDatabase } = require('../config/database');
const { User, Consulta, ContenidoEducativo } = require('../models');
require('dotenv').config();

// Script para inicializar la base de datos con datos de prueba
const inicializarBaseDatos = async () => {
  try {
    console.log('🔄 Iniciando script de inicialización...\n');

    // Probar conexión
    const conectado = await testConnection();
    if (!conectado) {
      console.error('❌ Error: No se pudo conectar a la base de datos');
      process.exit(1);
    }

    // Sincronizar modelos (ESTO ELIMINARÁ TODOS LOS DATOS)
    console.log('⚠️  ADVERTENCIA: Esto eliminará todos los datos existentes');
    console.log('🔄 Sincronizando base de datos...');
    await syncDatabase(true); // true = eliminar y recrear tablas

    console.log('\n📝 Creando usuarios de prueba...');

    // Crear usuarios de prueba
    const admin = await User.create({
      nombre: 'Admin',
      apellido: 'Sistema',
      email: 'admin@telemedicina.com',
      password: 'admin123',
      rol: 'admin',
      telefono: '3001234567'
    });
    console.log('✅ Admin creado');

    const medico = await User.create({
      nombre: 'Dr. Carlos',
      apellido: 'Pérez',
      email: 'medico@telemedicina.com',
      password: 'medico123',
      rol: 'medico',
      telefono: '3009876543'
    });
    console.log('✅ Médico creado');

    const paciente1 = await User.create({
      nombre: 'María',
      apellido: 'González',
      email: 'paciente1@test.com',
      password: 'paciente123',
      rol: 'paciente',
      telefono: '3005551234',
      comunidad: 'Comunidad Wayuu - Uribia',
      idioma: 'wayuunaiki',
      fecha_nacimiento: '1990-05-15',
      genero: 'femenino'
    });
    console.log('✅ Paciente 1 creado');

    const paciente2 = await User.create({
      nombre: 'José',
      apellido: 'Martínez',
      email: 'paciente2@test.com',
      password: 'paciente123',
      rol: 'paciente',
      telefono: '3005555678',
      comunidad: 'Comunidad Arhuaco - Manaure',
      idioma: 'español',
      fecha_nacimiento: '1985-08-20',
      genero: 'masculino'
    });
    console.log('✅ Paciente 2 creado');

    console.log('\n📋 Creando consultas de prueba...');

    // Crear consultas de prueba
    const consulta1 = await Consulta.create({
      paciente_id: paciente1.id,
      medico_id: medico.id,
      motivo: 'Dolor de cabeza frecuente',
      sintomas: 'Dolor de cabeza intenso que dura varios días, especialmente en las mañanas',
      estado: 'completada',
      prioridad: 'media',
      tipo_consulta: 'primera_vez',
      diagnostico: 'Cefalea tensional',
      tratamiento: 'Ibuprofeno 400mg cada 8 horas. Mejorar hábitos de sueño.',
      notas_medicas: 'Paciente refiere estrés laboral. Recomendar técnicas de relajación.',
      fecha_consulta: new Date(),
      fecha_atencion: new Date()
    });
    console.log('✅ Consulta 1 creada');

    const consulta2 = await Consulta.create({
      paciente_id: paciente2.id,
      motivo: 'Dolor abdominal',
      sintomas: 'Dolor en la parte baja del abdomen desde hace 2 días',
      estado: 'pendiente',
      prioridad: 'alta',
      tipo_consulta: 'urgencia',
      fecha_consulta: new Date()
    });
    console.log('✅ Consulta 2 creada');

    const consulta3 = await Consulta.create({
      paciente_id: paciente1.id,
      medico_id: medico.id,
      motivo: 'Control de presión arterial',
      sintomas: 'Ninguno, solo control rutinario',
      estado: 'en_proceso',
      prioridad: 'baja',
      tipo_consulta: 'seguimiento',
      fecha_consulta: new Date()
    });
    console.log('✅ Consulta 3 creada');

    console.log('\n📚 Creando contenido educativo de prueba...');

    // Crear contenido educativo de prueba
    const contenido1 = await ContenidoEducativo.create({
      titulo: 'Lavado correcto de manos',
      descripcion: 'Aprende la técnica adecuada para lavarte las manos y prevenir enfermedades',
      contenido: `
        <h2>¿Por qué es importante lavarse las manos?</h2>
        <p>El lavado de manos es una de las formas más efectivas de prevenir enfermedades.</p>
        
        <h3>Pasos para un lavado correcto:</h3>
        <ol>
          <li>Moja tus manos con agua limpia</li>
          <li>Aplica jabón suficiente</li>
          <li>Frota las palmas entre sí</li>
          <li>Frota el dorso de cada mano</li>
          <li>Entrelaza los dedos y fricciona</li>
          <li>Limpia las uñas</li>
          <li>Enjuaga con agua limpia</li>
          <li>Seca con toalla limpia o al aire</li>
        </ol>
        
        <p><strong>Duración:</strong> Al menos 20 segundos</p>
      `,
      categoria: 'higiene',
      idioma: 'español',
      tipo_contenido: 'texto',
      autor_id: medico.id,
      publicado: true,
      tags: ['higiene', 'prevencion', 'lavado_manos'],
      dificultad: 'basico'
    });
    console.log('✅ Contenido 1 creado');

    const contenido2 = await ContenidoEducativo.create({
      titulo: 'Alimentación saludable para niños',
      descripcion: 'Guía básica de nutrición infantil para prevenir la desnutrición',
      contenido: `
        <h2>Alimentación balanceada</h2>
        <p>Una buena alimentación es fundamental para el crecimiento de los niños.</p>
        
        <h3>Grupos de alimentos importantes:</h3>
        <ul>
          <li><strong>Proteínas:</strong> Carne, pescado, huevos, frijoles</li>
          <li><strong>Carbohidratos:</strong> Arroz, yuca, plátano, arepa</li>
          <li><strong>Vitaminas:</strong> Frutas y verduras frescas</li>
          <li><strong>Lácteos:</strong> Leche, queso, yogur</li>
        </ul>
        
        <h3>Recomendaciones:</h3>
        <ul>
          <li>5 comidas al día</li>
          <li>Beber suficiente agua</li>
          <li>Evitar dulces en exceso</li>
          <li>Incluir variedad de colores en los alimentos</li>
        </ul>
      `,
      categoria: 'nutricion',
      idioma: 'español',
      tipo_contenido: 'texto',
      autor_id: medico.id,
      publicado: true,
      tags: ['nutricion', 'infantil', 'alimentacion', 'prevencion'],
      dificultad: 'basico'
    });
    console.log('✅ Contenido 2 creado');

    const contenido3 = await ContenidoEducativo.create({
      titulo: 'Primeros auxilios básicos',
      descripcion: 'Qué hacer en caso de emergencias comunes',
      contenido: `
        <h2>Primeros Auxilios Básicos</h2>
        <p>Conocimientos básicos para actuar en emergencias.</p>
        
        <h3>En caso de cortaduras:</h3>
        <ol>
          <li>Lavar la herida con agua limpia</li>
          <li>Presionar con un paño limpio para detener el sangrado</li>
          <li>Cubrir con gasa o vendaje limpio</li>
          <li>Si el sangrado no se detiene, buscar ayuda médica</li>
        </ol>
        
        <h3>En caso de fiebre alta:</h3>
        <ul>
          <li>Medir la temperatura</li>
          <li>Aplicar paños de agua tibia en frente y axilas</li>
          <li>Dar líquidos abundantes</li>
          <li>Si la fiebre supera 39°C o persiste, buscar atención médica</li>
        </ul>
        
        <p><strong>⚠️ Recuerda:</strong> Estos son consejos básicos. Ante cualquier duda, busca ayuda médica profesional.</p>
      `,
      categoria: 'primeros_auxilios',
      idioma: 'español',
      tipo_contenido: 'texto',
      autor_id: medico.id,
      publicado: true,
      tags: ['primeros_auxilios', 'emergencias', 'prevencion'],
      dificultad: 'intermedio'
    });
    console.log('✅ Contenido 3 creado');

    console.log('\n✅ Base de datos inicializada exitosamente!\n');
    console.log('📋 Usuarios creados:');
    console.log('   - Admin: admin@telemedicina.com / admin123');
    console.log('   - Médico: medico@telemedicina.com / medico123');
    console.log('   - Paciente 1: paciente1@test.com / paciente123');
    console.log('   - Paciente 2: paciente2@test.com / paciente123\n');

    process.exit(0);
  } catch (error) {
    console.error('❌ Error al inicializar base de datos:', error);
    process.exit(1);
  }
};

// Ejecutar script
inicializarBaseDatos();