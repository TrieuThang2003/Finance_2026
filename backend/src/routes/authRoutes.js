const express = require('express');
const { forgotPassword, login, register, changePassword, changeEmail } = require('../controllers/authController');
const auth = require('../middleware/auth');

const router = express.Router();

router.post('/register', register);
router.post('/login', login);
router.post('/forgot-password', forgotPassword);
router.post('/change-password', auth(['user', 'admin']), changePassword);
router.post('/change-email', auth(['user', 'admin']), changeEmail);

module.exports = router;
