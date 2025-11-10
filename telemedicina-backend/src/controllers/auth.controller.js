const jwt = require('jsonwebtoken');
const { User } = require('../models');

// Generar JWT
const generarToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRE || '7d'
  });
};

// Registro de usuario
const registro = async (req, res) => {
  try {
    const {
      nombre,
      apellido,
      email,
      password,
      rol,
      telefono,
      comunidad,
      idioma,
      fecha_nacimiento,
      genero
    } = req.body;

    // Validar campos requeridos
    if (!nombre || !apellido || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Nombre, apellido, email y contraseña son requeridos'
      });
    }

    // Verificar si el email ya existe
    const usuarioExiste = await User.findOne({ where: { email } });
    if (usuarioExiste) {
      return res.status(400).json({
        success: false,
        message: 'El email ya está registrado'
      });
    }

    // Crear usuario
    const usuario = await User.create({
      nombre,
      apellido,
      email,
      password,
      rol: rol || 'paciente',
      telefono,
      comunidad,
      idioma: idioma || 'español',
      fecha_nacimiento,
      genero
    });

    // Generar token
    const token = generarToken(usuario.id);

    res.status(201).json({
      success: true,
      message: 'Usuario registrado exitosamente',
      data: {
        usuario,
        token
      }
    });
  } catch (error) {
    console.error('Error en registro:', error);
    res.status(500).json({
      success: false,
      message: 'Error al registrar usuario',
      error: error.message
    });
  }
};

// Login de usuario
const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Validar campos
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email y contraseña son requeridos'
      });
    }

    // Buscar usuario (incluir password para comparación)
    const usuario = await User.findOne({
      where: { email },
      attributes: { include: ['password'] }
    });

    if (!usuario) {
      return res.status(401).json({
        success: false,
        message: 'Credenciales inválidas'
      });
    }

    // Verificar si está activo
    if (!usuario.activo) {
      return res.status(401).json({
        success: false,
        message: 'Usuario inactivo. Contacte al administrador'
      });
    }

    // Comparar contraseñas
    const passwordValido = await usuario.compararPassword(password);
    if (!passwordValido) {
      return res.status(401).json({
        success: false,
        message: 'Credenciales inválidas'
      });
    }

    // Generar token
    const token = generarToken(usuario.id);

    // Remover password de la respuesta
    const usuarioRespuesta = usuario.toJSON();

    res.status(200).json({
      success: true,
      message: 'Login exitoso',
      data: {
        usuario: usuarioRespuesta,
        token
      }
    });
  } catch (error) {
    console.error('Error en login:', error);
    res.status(500).json({
      success: false,
      message: 'Error al iniciar sesión',
      error: error.message
    });
  }
};

// Obtener perfil del usuario autenticado
const obtenerPerfil = async (req, res) => {
  try {
    const usuario = req.usuario;

    res.status(200).json({
      success: true,
      data: usuario
    });
  } catch (error) {
    console.error('Error al obtener perfil:', error);
    res.status(500).json({
      success: false,
      message: 'Error al obtener perfil',
      error: error.message
    });
  }
};

module.exports = {
  registro,
  login,
  obtenerPerfil
};