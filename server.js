const express = require('express');
const initSqlJs = require('sql.js');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const cors = require('cors');
const path = require('path');
const fs = require('fs');

let db;
const PORT = process.env.PORT || 3000;
const DB_PATH = path.join(__dirname, 'school.db');
const JWT_SECRET = 'manara-school-secret-2026';

async function initDb() {
  const SQL = await initSqlJs();
  if (fs.existsSync(DB_PATH)) {
    const buf = fs.readFileSync(DB_PATH);
    db = new SQL.Database(buf);
  } else {
    db = new SQL.Database();
  }

  db.run(`
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL,
      role TEXT NOT NULL CHECK(role IN ('admin','teacher','student','parent')),
      name TEXT NOT NULL,
      extra_data TEXT DEFAULT '{}',
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  `);
  db.run(`
    CREATE TABLE IF NOT EXISTS school_data (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      data TEXT NOT NULL,
      updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  `);

  const row = db.exec("SELECT COUNT(*) as cnt FROM users");
  const count = row.length > 0 ? row[0].values[0][0] : 0;

  if (count === 0) {
    console.log('Seeding database...');
    seed();
  }
  saveDb();
}

function saveDb() {
  const data = db.export();
  fs.writeFileSync(DB_PATH, Buffer.from(data));
}

function seed() {
  const defaultSchoolData = {
    teachers: [
      { id: 1, name: 'أحمد سعيد', subject: 'الرياضيات', classes: ['5أ', '5ب', '6أ'] },
      { id: 2, name: 'نورة علي', subject: 'العلوم', classes: ['5أ', '5ب'] },
      { id: 3, name: 'محمد فهد', subject: 'العربية', classes: ['5أ', '5ب', '6أ'] },
      { id: 4, name: 'سارة ياسر', subject: 'الإنجليزية', classes: ['6أ'] },
    ],
    students: [
      { id: 1, name: 'أحمد محمد', class: '5أ', avatar: 'أ' },
      { id: 2, name: 'سارة خالد', class: '5أ', avatar: 'س' },
      { id: 3, name: 'محمد علي', class: '5أ', avatar: 'م' },
      { id: 4, name: 'نورة أحمد', class: '5ب', avatar: 'ن' },
      { id: 5, name: 'يوسف عمر', class: '5ب', avatar: 'ي' },
      { id: 6, name: 'لمى سامي', class: '5ب', avatar: 'ل' },
      { id: 7, name: 'عبدالله فهد', class: '6أ', avatar: 'ع' },
      { id: 8, name: 'رنا ناصر', class: '6أ', avatar: 'ر' },
      { id: 9, name: 'عمر حسن', class: '6أ', avatar: 'ع' },
    ],
    parents: [
      { id: 1, name: 'خالد أحمد', username: 'parent1', password: '123', children: [1, 2], phone: '07701234567', address: 'بغداد - الكرخ' },
      { id: 2, name: 'فهد علي', username: 'parent2', password: '123', children: [3, 7], phone: '07707654321', address: 'بغداد - الرصافة' },
    ],
    examSchedule: [
      { class: '5أ', subject: 'الرياضيات', date: '2026-06-01', time: '9:00 ص' },
      { class: '5أ', subject: 'العلوم', date: '2026-06-03', time: '9:00 ص' },
      { class: '5أ', subject: 'العربية', date: '2026-06-05', time: '9:00 ص' },
      { class: '5أ', subject: 'الإنجليزية', date: '2026-06-08', time: '9:00 ص' },
      { class: '5ب', subject: 'الرياضيات', date: '2026-06-01', time: '9:00 ص' },
      { class: '5ب', subject: 'العلوم', date: '2026-06-03', time: '9:00 ص' },
      { class: '5ب', subject: 'العربية', date: '2026-06-05', time: '9:00 ص' },
      { class: '5ب', subject: 'الإنجليزية', date: '2026-06-08', time: '9:00 ص' },
      { class: '6أ', subject: 'الرياضيات', date: '2026-06-02', time: '9:00 ص' },
      { class: '6أ', subject: 'العلوم', date: '2026-06-04', time: '9:00 ص' },
      { class: '6أ', subject: 'العربية', date: '2026-06-06', time: '9:00 ص' },
      { class: '6أ', subject: 'الإنجليزية', date: '2026-06-09', time: '9:00 ص' },
    ],
    leaveRequests: [],
    classes: ['5أ', '5ب', '6أ'],
    subjects: ['الرياضيات', 'العلوم', 'العربية', 'الإنجليزية', 'التاريخ', 'الجغرافيا'],
    schedule: [
      { day: 0, period: 0, class: '5أ', subject: 'الرياضيات', teacher: 1 },
      { day: 0, period: 1, class: '5ب', subject: 'العلوم', teacher: 2 },
      { day: 0, period: 2, class: '6أ', subject: 'العربية', teacher: 3 },
      { day: 0, period: 3, class: '6أ', subject: 'الرياضيات', teacher: 1 },
      { day: 1, period: 0, class: '5ب', subject: 'الرياضيات', teacher: 1 },
      { day: 1, period: 1, class: '5أ', subject: 'العربية', teacher: 3 },
      { day: 1, period: 2, class: '5أ', subject: 'الرياضيات', teacher: 1 },
      { day: 1, period: 3, class: '5ب', subject: 'الإنجليزية', teacher: 4 },
      { day: 2, period: 0, class: '6أ', subject: 'الرياضيات', teacher: 1 },
      { day: 2, period: 1, class: '5أ', subject: 'الرياضيات', teacher: 1 },
      { day: 2, period: 2, class: '5ب', subject: 'العربية', teacher: 3 },
      { day: 2, period: 3, class: '5ب', subject: 'الرياضيات', teacher: 1 },
      { day: 3, period: 0, class: '5أ', subject: 'العلوم', teacher: 2 },
      { day: 3, period: 1, class: '5ب', subject: 'الرياضيات', teacher: 1 },
      { day: 3, period: 2, class: '6أ', subject: 'الرياضيات', teacher: 1 },
      { day: 3, period: 3, class: '5أ', subject: 'الرياضيات', teacher: 1 },
      { day: 4, period: 0, class: '5أ', subject: 'الرياضيات', teacher: 1 },
      { day: 4, period: 1, class: '6أ', subject: 'الرياضيات', teacher: 1 },
      { day: 4, period: 2, class: '5ب', subject: 'الرياضيات', teacher: 1 },
      { day: 4, period: 3, class: '6أ', subject: 'الإنجليزية', teacher: 4 },
    ],
    periodTimes: ['8:00 - 8:45', '9:00 - 9:45', '10:00 - 10:45', '11:00 - 11:45'],
    gradePeriods: [
      { key: 'firstMonth', label: 'امتحان شهر أول', total: 100 },
      { key: 'secondMonth', label: 'امتحان شهر ثاني', total: 100 },
      { key: 'midYear', label: 'امتحان نصف السنة', total: 100 },
      { key: 'thirdMonth', label: 'امتحان شهر أول (ثاني)', total: 100 },
      { key: 'fourthMonth', label: 'امتحان شهر ثاني (ثاني)', total: 100 },
      { key: 'finalExam', label: 'امتحان نهاية السنة', total: 100 },
    ],
    gradeData: {
      'الرياضيات': { 1: { firstMonth: 85, secondMonth: 78, midYear: 92, thirdMonth: 80, fourthMonth: 88, finalExam: 95 }, 2: { firstMonth: 70, secondMonth: 75, midYear: 80, thirdMonth: 72, fourthMonth: 78, finalExam: 85 }, 3: { firstMonth: 90, secondMonth: 88, midYear: 94, thirdMonth: 86, fourthMonth: 91, finalExam: 97 }, 4: { firstMonth: 65, secondMonth: 70, midYear: 75, thirdMonth: 68, fourthMonth: 72, finalExam: 78 }, 5: { firstMonth: 80, secondMonth: 82, midYear: 85, thirdMonth: 78, fourthMonth: 84, finalExam: 88 }, 6: { firstMonth: 55, secondMonth: 60, midYear: 65, thirdMonth: 58, fourthMonth: 62, finalExam: 68 }, 7: { firstMonth: 75, secondMonth: 80, midYear: 82, thirdMonth: 76, fourthMonth: 81, finalExam: 86 }, 8: { firstMonth: 88, secondMonth: 85, midYear: 90, thirdMonth: 82, fourthMonth: 87, finalExam: 93 }, 9: { firstMonth: 60, secondMonth: 65, midYear: 70, thirdMonth: 62, fourthMonth: 68, finalExam: 72 } },
      'العلوم': { 1: { firstMonth: 78, secondMonth: 82, midYear: 85, thirdMonth: 80, fourthMonth: 86, finalExam: 90 }, 2: { firstMonth: 72, secondMonth: 76, midYear: 80, thirdMonth: 74, fourthMonth: 78, finalExam: 82 }, 3: { firstMonth: 85, secondMonth: 88, midYear: 90, thirdMonth: 82, fourthMonth: 87, finalExam: 92 }, 4: { firstMonth: 60, secondMonth: 65, midYear: 70, thirdMonth: 62, fourthMonth: 68, finalExam: 72 }, 5: { firstMonth: 75, secondMonth: 78, midYear: 82, thirdMonth: 76, fourthMonth: 80, finalExam: 84 }, 6: { firstMonth: 50, secondMonth: 55, midYear: 60, thirdMonth: 52, fourthMonth: 58, finalExam: 62 }, 7: { firstMonth: 70, secondMonth: 74, midYear: 78, thirdMonth: 72, fourthMonth: 76, finalExam: 80 }, 8: { firstMonth: 82, secondMonth: 80, midYear: 86, thirdMonth: 78, fourthMonth: 84, finalExam: 88 }, 9: { firstMonth: 55, secondMonth: 60, midYear: 65, thirdMonth: 58, fourthMonth: 62, finalExam: 68 } },
      'العربية': { 1: { firstMonth: 80, secondMonth: 85, midYear: 88, thirdMonth: 82, fourthMonth: 86, finalExam: 90 }, 2: { firstMonth: 75, secondMonth: 78, midYear: 82, thirdMonth: 76, fourthMonth: 80, finalExam: 85 }, 3: { firstMonth: 88, secondMonth: 90, midYear: 92, thirdMonth: 86, fourthMonth: 91, finalExam: 95 }, 4: { firstMonth: 62, secondMonth: 68, midYear: 72, thirdMonth: 64, fourthMonth: 70, finalExam: 74 }, 5: { firstMonth: 78, secondMonth: 80, midYear: 84, thirdMonth: 76, fourthMonth: 82, finalExam: 86 }, 6: { firstMonth: 52, secondMonth: 58, midYear: 62, thirdMonth: 54, fourthMonth: 60, finalExam: 64 }, 7: { firstMonth: 72, secondMonth: 76, midYear: 80, thirdMonth: 74, fourthMonth: 78, finalExam: 82 }, 8: { firstMonth: 85, secondMonth: 82, midYear: 88, thirdMonth: 80, fourthMonth: 86, finalExam: 90 }, 9: { firstMonth: 58, secondMonth: 62, midYear: 68, thirdMonth: 60, fourthMonth: 65, finalExam: 70 } },
    },
    attendanceData: {
      'الرياضيات': { '5أ': { '2026-05-01': { 1: true, 2: true, 3: false }, '2026-05-02': { 1: true, 2: false, 3: true }, '2026-05-03': { 1: false, 2: true, 3: true } }, '5ب': { '2026-05-01': { 4: true, 5: false, 6: true }, '2026-05-02': { 4: false, 5: true, 6: true } }, '6أ': { '2026-05-01': { 7: true, 8: true, 9: false }, '2026-05-02': { 7: true, 8: false, 9: true } } },
      'العلوم': { '5أ': { '2026-05-01': { 1: true, 2: true, 3: true }, '2026-05-02': { 1: false, 2: true, 3: true } } },
      'العربية': { '5أ': { '2026-05-01': { 1: true, 2: false, 3: true }, '2026-05-02': { 1: true, 2: true, 3: true } } },
    },
    files: [
      { id: 1, subject: 'الرياضيات', class: '5أ', title: 'تمارين الفصل الرابع', file: 'تمارين_الرياضيات.pdf' },
      { id: 2, subject: 'الرياضيات', class: '6أ', title: 'نظرية فيثاغورس', file: 'نظرية_فيثاغورس.pdf' },
    ],
    notifications: [
      { title: 'بدء العام الدراسي', desc: 'تم بدء العام الدراسي الجديد', time: 'منذ يوم', icon: 'fa-calendar', color: 'text-blue-600', bg: 'bg-blue-100' },
    ],
    nextId: 100,
  };
  // Initialize grade data for all students/subjects
  defaultSchoolData.subjects.forEach(sub => {
    if (!defaultSchoolData.gradeData[sub]) defaultSchoolData.gradeData[sub] = {};
    defaultSchoolData.students.forEach(s => {
      if (!defaultSchoolData.gradeData[sub][s.id]) {
        defaultSchoolData.gradeData[sub][s.id] = {};
        defaultSchoolData.gradePeriods.forEach(p => { defaultSchoolData.gradeData[sub][s.id][p.key] = 0; });
      }
    });
  });

  db.run('INSERT INTO school_data (data) VALUES (?)', [JSON.stringify(defaultSchoolData)]);

  const hash = (pw) => bcrypt.hashSync(pw, 10);
  db.run('INSERT INTO users (username, password, role, name) VALUES (?,?,?,?)', ['admin', hash('admin123'), 'admin', 'مدير المدرسة']);
  defaultSchoolData.teachers.forEach(t => {
    db.run('INSERT INTO users (username, password, role, name, extra_data) VALUES (?,?,?,?,?)', [t.name.replace(/\s+/g, ''), hash('teacher123'), 'teacher', t.name, JSON.stringify({ subject: t.subject, classes: t.classes })]);
  });
  defaultSchoolData.students.forEach(s => {
    db.run('INSERT INTO users (username, password, role, name, extra_data) VALUES (?,?,?,?,?)', [s.name.replace(/\s+/g, ''), hash('student123'), 'student', s.name, JSON.stringify({ class: s.class, avatar: s.avatar })]);
  });
  defaultSchoolData.parents.forEach(p => {
    db.run('INSERT INTO users (username, password, role, name, extra_data) VALUES (?,?,?,?,?)', [p.username, hash(p.password), 'parent', p.name, JSON.stringify({ children: p.children, phone: p.phone, address: p.address })]);
  });

  console.log('Seed complete.');
  console.log('  Admin: admin / admin123');
  console.log('  Teachers: [name] / teacher123 (e.g. أحمدسعيد / teacher123)');
  console.log('  Students: [name] / student123 (e.g. أحمدمحمد / student123)');
  console.log('  Parents: parent1 / 123, parent2 / 123');
}

// ===== Express Setup =====
const app = express();
app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(express.static(path.join(__dirname, 'public')));

// ===== Auth Middleware =====
function auth(req, res, next) {
  const ah = req.headers.authorization;
  if (!ah || !ah.startsWith('Bearer ')) return res.status(401).json({ error: 'Unauthorized' });
  try {
    req.user = jwt.verify(ah.split(' ')[1], JWT_SECRET);
    next();
  } catch { res.status(401).json({ error: 'Invalid token' }); }
}

function adminOnly(req, res, next) {
  if (req.user.role !== 'admin') return res.status(403).json({ error: 'Forbidden' });
  next();
}

// ===== Routes =====

// Login
app.post('/api/login', (req, res) => {
  const { username, password } = req.body;
  if (!username || !password) return res.status(400).json({ error: 'الرجاء إدخال اسم المستخدم وكلمة المرور' });
  const stmt = db.prepare('SELECT * FROM users WHERE username = ?');
  stmt.bind([username]);
  let user = null;
  if (stmt.step()) user = stmt.getAsObject();
  stmt.free();
  if (!user || !bcrypt.compareSync(password, user.password)) {
    return res.status(401).json({ error: 'اسم المستخدم أو كلمة المرور غير صحيحة' });
  }
  const token = jwt.sign({ id: user.id, username: user.username, role: user.role, name: user.name }, JWT_SECRET, { expiresIn: '30d' });
  res.json({ token, user: { id: user.id, username: user.username, role: user.role, name: user.name, extraData: JSON.parse(user.extra_data) } });
});

// Get school data
app.get('/api/data', auth, (req, res) => {
  const stmt = db.prepare('SELECT data FROM school_data ORDER BY id DESC LIMIT 1');
  let row = null;
  if (stmt.step()) row = stmt.getAsObject();
  stmt.free();
  res.json(row ? JSON.parse(row.data) : {});
});

// Get data version (for polling)
app.get('/api/data/version', auth, (req, res) => {
  const stmt = db.prepare("SELECT updated_at FROM school_data ORDER BY id DESC LIMIT 1");
  let row = null;
  if (stmt.step()) row = stmt.getAsObject();
  stmt.free();
  res.json({ updated_at: row ? row.updated_at : null });
});

// Save school data
app.put('/api/data', auth, adminOnly, (req, res) => {
  db.run("UPDATE school_data SET data = ?, updated_at = CURRENT_TIMESTAMP WHERE id = (SELECT id FROM school_data ORDER BY id DESC LIMIT 1)", [JSON.stringify(req.body)]);
  saveDb();
  res.json({ success: true });
});

// Create user account (admin only)
app.post('/api/users', auth, adminOnly, (req, res) => {
  const { username, password, role, name, extraData } = req.body;
  if (!username || !password || !role || !name) {
    return res.status(400).json({ error: 'جميع الحقول مطلوبة' });
  }
  const stmt = db.prepare('SELECT id FROM users WHERE username = ?');
  stmt.bind([username]);
  if (stmt.step()) { stmt.free(); return res.status(400).json({ error: 'اسم المستخدم موجود مسبقاً' }); }
  stmt.free();
  const hashed = bcrypt.hashSync(password, 10);
  db.run('INSERT INTO users (username, password, role, name, extra_data) VALUES (?,?,?,?,?)',
    [username, hashed, role, name, JSON.stringify(extraData || {})]);
  saveDb();
  res.json({ success: true, message: 'تم إنشاء الحساب بنجاح' });
});

// Change password (any authenticated user)
app.put('/api/users/password', auth, (req, res) => {
  const { currentPassword, newPassword } = req.body;
  if (!currentPassword || !newPassword) {
    return res.status(400).json({ error: 'جميع الحقول مطلوبة' });
  }
  if (newPassword.length < 6) {
    return res.status(400).json({ error: 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' });
  }
  const stmt = db.prepare('SELECT password FROM users WHERE id = ?');
  stmt.bind([req.user.id]);
  let row = null;
  if (stmt.step()) row = stmt.getAsObject();
  stmt.free();
  if (!row || !bcrypt.compareSync(currentPassword, row.password)) {
    return res.status(401).json({ error: 'كلمة المرور الحالية غير صحيحة' });
  }
  const hashed = bcrypt.hashSync(newPassword, 10);
  db.run('UPDATE users SET password = ? WHERE id = ?', [hashed, req.user.id]);
  saveDb();
  res.json({ success: true, message: 'تم تغيير كلمة المرور بنجاح' });
});

// Gemini AI chat (server-side, uses GEMINI_API_KEY from environment)
app.post('/api/ai/chat', auth, async (req, res) => {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    return res.status(400).json({ error: 'مفتاح Gemini API غير مضبوط على الخادم' });
  }
  const { contents } = req.body;
  if (!contents || !Array.isArray(contents)) {
    return res.status(400).json({ error: 'الرجاء إرسال محتوى صحيح' });
  }
  try {
    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=${apiKey}`,
      { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({
        contents,
        safetySettings: [
          { category: 'HARM_CATEGORY_HARASSMENT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
          { category: 'HARM_CATEGORY_HATE_SPEECH', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
          { category: 'HARM_CATEGORY_SEXUALLY_EXPLICIT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
          { category: 'HARM_CATEGORY_DANGEROUS_CONTENT', threshold: 'BLOCK_MEDIUM_AND_ABOVE' },
        ]
      }) }
    );
    const data = await geminiRes.json();
    if (!geminiRes.ok) {
      const msg = data.error?.message || data.error?.status || JSON.stringify(data.error);
      return res.status(400).json({ error: msg });
    }
    res.json({ candidates: data.candidates });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ===== Start =====
initDb().then(() => {
  app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 Server running at http://localhost:${PORT}`);
    console.log(`📁 Serving static files from public/`);
    if (process.env.GEMINI_API_KEY) {
      console.log(`🤖 Gemini AI: مفعل (GEMINI_API_KEY موجود)`);
    } else {
      console.log(`🤖 Gemini AI: غير مفعل — استخدم متغير البيئة GEMINI_API_KEY لتفعيل المساعد الذكي`);
      console.log(`   مثال (Windows): set GEMINI_API_KEY=your_key_here && node server.js`);
    }
  });
}).catch(err => {
  console.error('Failed to initialize:', err);
});
