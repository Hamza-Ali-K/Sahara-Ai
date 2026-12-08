require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const mysql = require('mysql2/promise');

const app = express();
app.use(cors());
app.use(express.json());

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
});

const sign = (u) => jwt.sign({ id: u.id, name: u.name, email: u.email }, process.env.JWT_SECRET, { expiresIn: '7d' });

function auth(req, res, next) {
  const token = (req.headers.authorization || '').replace('Bearer ', '');
  try {
    req.user = jwt.verify(token, process.env.JWT_SECRET);
    next();
  } catch (e) {
    res.status(401).json({ error: 'Please log in again.' });
  }
}

const emailRe = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

// ---------- Auth ----------
app.post('/api/auth/register', async (req, res) => {
  const { name, email, password } = req.body || {};
  if (!name || !emailRe.test(email || '') || (password || '').length < 6)
    return res.status(400).json({ error: 'Name, valid email and a 6+ character password are required.' });
  try {
    const hash = await bcrypt.hash(password, 10);
    const [r] = await pool.execute('INSERT INTO users (name, email, password_hash) VALUES (?,?,?)',
      [name.trim(), email.trim().toLowerCase(), hash]);
    const user = { id: r.insertId, name: name.trim(), email: email.trim().toLowerCase() };
    res.status(201).json({ token: sign(user), user });
  } catch (e) {
    if (e.code === 'ER_DUP_ENTRY') return res.status(409).json({ error: 'An account with this email already exists.' });
    console.error(e);
    res.status(500).json({ error: 'Server error.' });
  }
});

app.post('/api/auth/login', async (req, res) => {
  const { email, password } = req.body || {};
  const [rows] = await pool.execute('SELECT * FROM users WHERE email = ?', [(email || '').trim().toLowerCase()]);
  const u = rows[0];
  if (!u || !(await bcrypt.compare(password || '', u.password_hash)))
    return res.status(401).json({ error: 'Email or password is incorrect.' });
  const user = { id: u.id, name: u.name, email: u.email };
  res.json({ token: sign(user), user });
});

// ---------- Medicines (JSON keys match the Flutter Medicine model) ----------
const SELECT_MED = `
  SELECT m.id, m.name, m.dosage, m.type, m.meal, m.hour, m.minute, m.notes,
         (SELECT DATE_FORMAT(MAX(l.taken_on), '%Y-%m-%d') FROM dose_logs l
           WHERE l.medicine_id = m.id AND l.taken_on = CURDATE()) AS lastTaken
  FROM medicines m WHERE m.user_id = ?`;

app.get('/api/medicines', auth, async (req, res) => {
  const [rows] = await pool.execute(`${SELECT_MED} ORDER BY m.hour, m.minute`, [req.user.id]);
  res.json(rows);
});

app.post('/api/medicines', auth, async (req, res) => {
  const { name, dosage, type = 'tablet', meal = 'anytime', hour, minute, notes = '' } = req.body || {};
  if (!name || !dosage || !Number.isInteger(hour) || !Number.isInteger(minute) || hour < 0 || hour > 23 || minute < 0 || minute > 59)
    return res.status(400).json({ error: 'Name, dosage and a valid time are required.' });
  try {
    const [r] = await pool.execute(
      'INSERT INTO medicines (user_id, name, dosage, type, meal, hour, minute, notes) VALUES (?,?,?,?,?,?,?,?)',
      [req.user.id, name.trim(), dosage.trim(), type, meal, hour, minute, notes]);
    const [rows] = await pool.execute(`${SELECT_MED} AND m.id = ?`, [req.user.id, r.insertId]);
    res.status(201).json(rows[0]);
  } catch (e) {
    if (e.code === 'ER_DUP_ENTRY') return res.status(409).json({ error: 'This medicine is already added at the same time.' });
    console.error(e);
    res.status(500).json({ error: 'Server error.' });
  }
});

// Mark as taken (today)
app.post('/api/medicines/:id/taken', auth, async (req, res) => {
  const [own] = await pool.execute('SELECT id FROM medicines WHERE id = ? AND user_id = ?', [req.params.id, req.user.id]);
  if (!own.length) return res.status(404).json({ error: 'Medicine not found.' });
  await pool.execute('INSERT IGNORE INTO dose_logs (medicine_id, taken_on) VALUES (?, CURDATE())', [req.params.id]);
  res.json({ ok: true });
});

// Undo today's "taken"
app.delete('/api/medicines/:id/taken', auth, async (req, res) => {
  await pool.execute(
    `DELETE l FROM dose_logs l JOIN medicines m ON m.id = l.medicine_id
      WHERE m.id = ? AND m.user_id = ? AND l.taken_on = CURDATE()`, [req.params.id, req.user.id]);
  res.json({ ok: true });
});

app.delete('/api/medicines/:id', auth, async (req, res) => {
  await pool.execute('DELETE FROM medicines WHERE id = ? AND user_id = ?', [req.params.id, req.user.id]);
  res.json({ ok: true });
});

app.get('/api/health', (_, res) => res.json({ status: 'ok' }));

app.listen(process.env.PORT || 3000, () => console.log('Sahaara API running on port ' + (process.env.PORT || 3000)));
