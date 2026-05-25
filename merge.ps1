# Merge three HTML files into one
$ayman = [System.IO.File]::ReadAllText("C:\ayman\ayman.html")
$teacher = [System.IO.File]::ReadAllText("C:\ayman\teacher.html")
$student = [System.IO.File]::ReadAllText("C:\ayman\student.html")

# Extract CSS
$m = [regex]::Match($ayman, '<style>(.*?)</style>', [System.Text.RegularExpressions.RegexOptions]::Singleline)
$aymanCss = $m.Groups[1].Value
$m = [regex]::Match($teacher, '<style>(.*?)</style>', [System.Text.RegularExpressions.RegexOptions]::Singleline)
$teacherCss = $m.Groups[1].Value
$m = [regex]::Match($student, '<style>(.*?)</style>', [System.Text.RegularExpressions.RegexOptions]::Singleline)
$studentCss = $m.Groups[1].Value

# Transform CSS modal classes
$teacherCss = $teacherCss -replace '\.assign-modal', '.teacher-assign-modal'
$teacherCss = $teacherCss -replace '\.msg-modal', '.teacher-msg-modal'
$teacherCss = $teacherCss -replace '\.notif-modal', '.teacher-notif-modal'
$teacherCss = $teacherCss -replace '\.week-modal', '.teacher-week-modal'
$teacherCss = $teacherCss -replace '\.settings-modal', '.teacher-settings-modal'
$teacherCss = $teacherCss -replace '\.bulknotif-modal', '.teacher-bulknotif-modal'

$studentCss = $studentCss -replace '\.profile-modal', '.student-profile-modal'
$studentCss = $studentCss -replace '\.subject-modal', '.student-subject-modal'
$studentCss = $studentCss -replace '\.week-modal', '.student-week-modal'
$studentCss = $studentCss -replace '\.settings-modal', '.student-settings-modal'
$studentCss = $studentCss -replace '\.notif-modal', '.student-notif-modal'
$studentCss = $studentCss -replace '\.homework-modal', '.student-homework-modal'

# ===== Extract Teacher Body HTML =====
$teacherBody = [regex]::Match($teacher, '<body[^>]*>\s*(.*?)(?=<div class="(?:week|assign|msg|notif|settings|bulknotif)-modal)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value
if (-not $teacherBody) {
    $teacherBody = [regex]::Match($teacher, '<body[^>]*>\s*(.*?)(?=<!-- نافذة الجدول الأسبوعي)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value
}

# Transform teacher HTML onclick handlers
$replaces = @{
    'onclick="showSettingsModal()"' = 'onclick="showTeacherSettingsModal()"'
    'onclick="showWeekModal()"' = 'onclick="showTeacherWeekModal()"'
    'onclick="showNotificationsModal()"' = 'onclick="showTeacherNotifModal()"'
    'onclick="showBulkNotifModal()"' = 'onclick="showTeacherBulkNotifModal()"'
    'href="ayman.html"' = 'href="#" onclick="logout()"'
}
foreach ($k in $replaces.Keys) { $teacherBody = $teacherBody -replace [regex]::Escape($k), $replaces[$k] }

# Extract Teacher Modals
$teacherModals = @()
$tModals = @(
    @{ pattern = '(<!-- نافذة الجدول الأسبوعي -->.*?)(?=<!-- نافذة الإشعارات -->)'; idFrom = 'weekModal'; idTo = 'teacherWeekModal'; clsFrom = 'week-modal'; clsTo = 'teacher-week-modal' },
    @{ pattern = '(<!-- نافذة الإشعارات -->.*?)(?=<!-- نافذة إشعار جماعي -->)'; idFrom = 'notifModal'; idTo = 'teacherNotifModal'; clsFrom = 'notif-modal'; clsTo = 'teacher-notif-modal' },
    @{ pattern = '(<!-- نافذة إشعار جماعي -->.*?)(?=<!-- نافذة الإعدادات -->)'; idFrom = 'bulkNotifModal'; idTo = 'teacherBulkNotifModal'; clsFrom = 'bulknotif-modal'; clsTo = 'teacher-bulknotif-modal' },
    @{ pattern = '(<!-- نافذة الإعدادات -->.*?)(?=<script>)'; idFrom = 'settingsModal'; idTo = 'teacherSettingsModal'; clsFrom = 'settings-modal'; clsTo = 'teacher-settings-modal' }
)
foreach ($tm in $tModals) {
    $m = [regex]::Match($teacher, $tm.pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if ($m.Success) {
        $html = $m.Groups[1].Value
        $html = $html -replace "id=`"$($tm.idFrom)`"", "id=`"$($tm.idTo)`""
        $html = $html -replace "class=`"$($tm.clsFrom)`"", "class=`"$($tm.clsTo)`""
        # Function name replacements
        $html = $html -replace 'closeWeekModal\(\)', 'closeTeacherWeekModal()'
        $html = $html -replace 'closeNotificationsModal\(\)', 'closeTeacherNotifModal()'
        $html = $html -replace 'closeBulkNotifModal\(\)', 'closeTeacherBulkNotifModal()'
        $html = $html -replace 'closeSettingsModal\(\)', 'closeTeacherSettingsModal()'
        $html = $html -replace 'showBulkNotifModal\(\)', 'showTeacherBulkNotifModal()'
        $html = $html -replace 'changePassword\(event\)', 'changePassword(event)'
        $html = $html -replace 'onclick="setTheme', 'onclick="teacherSetTheme'
        $html = $html -replace 'onclick="setLanguage', 'onclick="teacherSetLanguage'
        $html = $html -replace 'id="themeLight"', 'id="teacherThemeLight"'
        $html = $html -replace 'id="themeDark"', 'id="teacherThemeDark"'
        $html = $html -replace 'id="langAr"', 'id="teacherLangAr"'
        $html = $html -replace 'id="langEn"', 'id="teacherLangEn"'
        $html = $html -replace 'id="currentPass"', 'id="teacherCurrentPass"'
        $html = $html -replace 'id="newPass"', 'id="teacherNewPass"'
        $html = $html -replace 'id="confirmPass"', 'id="teacherConfirmPass"'
        $teacherModals += $html
    }
}

# ===== Extract Student Body HTML =====
$studentBody = [regex]::Match($student, '<body[^>]*>\s*(.*?)(?=<div class="(?:profile|subject|week|notif|homework|settings)-modal)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value
if (-not $studentBody) {
    $studentBody = [regex]::Match($student, '<body[^>]*>\s*(.*?)(?=<div class="profile-modal)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value
}

$studentBody = $studentBody -replace 'onclick="showProfileModal\(\)"', 'onclick="showStudentProfileModal()"'
$studentBody = $studentBody -replace 'onclick="showWeekModal\(\)"', 'onclick="showStudentWeekModal()"'
$studentBody = $studentBody -replace 'onclick="showHomeworkModal\(\)"', 'onclick="showStudentHomeworkModal()"'
$studentBody = $studentBody -replace 'onclick="showNotificationsModal\(\)"', 'onclick="showStudentNotifModal()"'
$studentBody = $studentBody -replace 'onclick="showSettingsModal\(\)"', 'onclick="showStudentSettingsModal()"'
$studentBody = $studentBody -replace 'onclick="showSubjectModal\(', 'onclick="showStudentSubjectModal('
$studentBody = $studentBody -replace 'href="ayman\.html"', 'href="#" onclick="logout()"'
$studentBody = $studentBody -replace 'onclick="changeScheduleDay\(', 'onclick="studentChangeScheduleDay('
$studentBody = $studentBody -replace 'onclick="filterTodos\(', 'onclick="studentFilterTodos('
$studentBody = $studentBody -replace 'onclick="toggleTaskForm\(\)"', 'onclick="studentToggleTaskForm()"'
$studentBody = $studentBody -replace 'onclick="deleteTask\(', 'onclick="studentDeleteTask('
$studentBody = $studentBody -replace 'onclick="toggleTodo\(', 'onclick="studentToggleTodo('
$studentBody = $studentBody -replace 'onsubmit="addTask\(event\)"', 'onsubmit="studentAddTask(event)"'

# Extract Student Modals
$sModals = @()
$stModals = @(
    @{ pattern = '(<div class="profile-modal".*?)(?=<div class="subject-modal)'; idFrom = 'profileModal'; idTo = 'studentProfileModal'; clsFrom = 'profile-modal'; clsTo = 'student-profile-modal' },
    @{ pattern = '(<div class="subject-modal".*?)(?=<div class="week-modal)'; idFrom = 'subjectModal'; idTo = 'studentSubjectModal'; clsFrom = 'subject-modal'; clsTo = 'student-subject-modal' },
    @{ pattern = '(<div class="week-modal".*?)(?=<!-- نافذة مراسلة الاستاذ|<!-- نافذة الإشعارات كاملة)'; idFrom = 'weekModal'; idTo = 'studentWeekModal'; clsFrom = 'week-modal'; clsTo = 'student-week-modal' },
    @{ pattern = '(<div class="notif-modal".*?)(?=<!-- نافذة رفع الواجبات)'; idFrom = 'notifModal'; idTo = 'studentNotifModal'; clsFrom = 'notif-modal'; clsTo = 'student-notif-modal' },
    @{ pattern = '(<div class="homework-modal".*?)(?=<!-- نافذة الإعدادات)'; idFrom = 'homeworkModal'; idTo = 'studentHomeworkModal'; clsFrom = 'homework-modal'; clsTo = 'student-homework-modal' },
    @{ pattern = '(<div class="settings-modal".*?)(?=<script>)'; idFrom = 'settingsModal'; idTo = 'studentSettingsModal'; clsFrom = 'settings-modal'; clsTo = 'student-settings-modal' }
)
foreach ($sm in $stModals) {
    $m = [regex]::Match($student, $sm.pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if ($m.Success) {
        $html = $m.Groups[1].Value
        $html = $html -replace "id=`"$($sm.idFrom)`"", "id=`"$($sm.idTo)`""
        $html = $html -replace "class=`"$($sm.clsFrom)`"", "class=`"$($sm.clsTo)`""
        # Function renames
        $html = $html -replace 'closeProfileModal\(\)', 'closeStudentProfileModal()'
        $html = $html -replace 'closeSubjectModal\(\)', 'closeStudentSubjectModal()'
        $html = $html -replace 'closeWeekModal\(\)', 'closeStudentWeekModal()'
        $html = $html -replace 'closeNotificationsModal\(\)', 'closeStudentNotifModal()'
        $html = $html -replace 'closeHomeworkModal\(\)', 'closeStudentHomeworkModal()'
        $html = $html -replace 'closeSettingsModal\(\)', 'closeStudentSettingsModal()'
        $html = $html -replace 'submitHomework\(\)', 'studentSubmitHomework()'
        $html = $html -replace 'onsubmit="sendSubjectMessage\(event\)"', 'onsubmit="studentSendSubjectMessage(event)"'
        $html = $html -replace 'changePassword\(event\)', 'changePassword(event)'
        $html = $html -replace 'onclick="setTheme', 'onclick="studentSetTheme'
        $html = $html -replace 'onclick="setLanguage', 'onclick="studentSetLanguage'
        $html = $html -replace 'id="themeLight"', 'id="studentThemeLight"'
        $html = $html -replace 'id="themeDark"', 'id="studentThemeDark"'
        $html = $html -replace 'id="langAr"', 'id="studentLangAr"'
        $html = $html -replace 'id="langEn"', 'id="studentLangEn"'
        $html = $html -replace 'id="currentPass"', 'id="studentCurrentPass"'
        $html = $html -replace 'id="newPass"', 'id="studentNewPass"'
        $html = $html -replace 'id="confirmPass"', 'id="studentConfirmPass"'
        $sModals += $html
    }
}

# Extract header (everything up to </head>)
$headerEnd = [regex]::Match($ayman, '(<!DOCTYPE html>.*?</head>)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value

# Extract animated background
$animBg = [regex]::Match($ayman, '(<!-- خلفية متحركة -->.*?)(?=<!-- ===== صفحة تسجيل الدخول)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value

# Extract login section
$loginSection = [regex]::Match($ayman, '(<!-- ===== صفحة تسجيل الدخول ===== -->.*?)(?=<!-- ===== واجهة المدير)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value

# Extract admin section (from <!-- ===== واجهة المدير ===== --> up to the modals)
$adminSection = [regex]::Match($ayman, '(<!-- ===== واجهة المدير ===== -->.*?)(?=<!-- مودال: إضافة/تعديل مدرس)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value

# Extract admin modals
$adminModals = [regex]::Match($ayman, '(<!-- مودال: إضافة/تعديل مدرس -->.*?)(?=<script>)', [System.Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value

# Build the merged HTML
$mergedHtml = @"
$headerEnd
<style>
$aymanCss

/* === من teacher.html === */
$teacherCss

/* === من student.html === */
$studentCss
    </style>
</head>
<body>
    $animBg

    $loginSection

    $adminSection

    <!-- ===== واجهة الاستاذ ===== -->
    <div id="teacherSection" class="hidden">
        $teacherBody

$($teacherModals -join "`n`n")

    </div>

    <!-- ===== واجهة الطالب ===== -->
    <div id="studentSection" class="hidden">
        $studentBody

$($sModals -join "`n`n")

    </div>

    $adminModals

    <script>
        // ===== بيانات المدرسة (المصدر الموحد) =====
        const schoolData = {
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
            classes: ['5أ', '5ب', '6أ'],
            subjects: ['الرياضيات', 'العلوم', 'العربية', 'الإنجليزية', 'التاريخ', 'الجغرافيا'],
            schedule: [
                { day: 0, period: 0, class: '5أ', subject: 'الرياضيات', teacher: 1 },
                { day: 0, period: 1, class: '5ب', subject: 'الرياضيات', teacher: 1 },
                { day: 0, period: 3, class: '6أ', subject: 'الرياضيات', teacher: 1 },
                { day: 1, period: 0, class: '5ب', subject: 'الرياضيات', teacher: 1 },
                { day: 1, period: 2, class: '5أ', subject: 'الرياضيات', teacher: 1 },
                { day: 2, period: 0, class: '6أ', subject: 'الرياضيات', teacher: 1 },
                { day: 2, period: 1, class: '5أ', subject: 'الرياضيات', teacher: 1 },
                { day: 2, period: 3, class: '5ب', subject: 'الرياضيات', teacher: 1 },
                { day: 3, period: 1, class: '5ب', subject: 'الرياضيات', teacher: 1 },
                { day: 3, period: 2, class: '6أ', subject: 'الرياضيات', teacher: 1 },
                { day: 3, period: 3, class: '5أ', subject: 'الرياضيات', teacher: 1 },
                { day: 4, period: 0, class: '5أ', subject: 'الرياضيات', teacher: 1 },
                { day: 4, period: 1, class: '6أ', subject: 'الرياضيات', teacher: 1 },
                { day: 4, period: 2, class: '5ب', subject: 'الرياضيات', teacher: 1 },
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
            gradeData: {},
            attendanceData: {},
            files: [
                { id: 1, subject: 'الرياضيات', class: '5أ', title: 'تمارين الفصل الرابع', file: 'تمارين_الرياضيات.pdf' },
                { id: 2, subject: 'الرياضيات', class: '6أ', title: 'نظرية فيثاغورس', file: 'نظرية_فيثاغورس.pdf' },
            ],
            notifications: [
                { title: 'بدء العام الدراسي', desc: 'تم بدء العام الدراسي الجديد', time: 'منذ يوم', icon: 'fa-calendar', color: 'text-blue-600', bg: 'bg-blue-100' },
            ],
            nextId: 100,
        };
        schoolData.classes.forEach(c => {
            if (!document.querySelector('#agClass option[value="' + c + '"]')) {
                const opt = document.createElement('option'); opt.value = c; opt.textContent = c;
                document.getElementById('agClass').appendChild(opt);
            }
        });

        // تهيئة الدرجات
        schoolData.subjects.forEach(sub => {
            schoolData.gradeData[sub] = {};
            schoolData.students.forEach(s => {
                schoolData.gradeData[sub][s.id] = {};
                schoolData.gradePeriods.forEach(p => { schoolData.gradeData[sub][s.id][p.key] = Math.floor(Math.random() * 30) + 60; });
            });
        });

        // ===== المتغيرات العامة =====
        let editingTeacherId = null;
        let editingStudentId = null;
        let currentLang = 'ar';
        let teacherIdCounter = schoolData.teachers.length + 1;
        let studentIdCounter = schoolData.students.length + 1;
        let fileIdCounter = schoolData.files.length + 1;

        const dayNames = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
        const dayNamesEn = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

        // ===== دوال الترجمة =====
        function tr(key) { return currentLang === 'ar' ? key : (trEn[key] || key); }
        const trEn = {
            'القائمة': 'Menu', 'الرئيسية': 'Dashboard', 'المدرسين': 'Teachers', 'الطلاب': 'Students',
            'الصفوف': 'Classes', 'المواد': 'Subjects', 'الجدول': 'Schedule', 'الدرجات': 'Grades',
            'الغياب': 'Attendance', 'الملفات': 'Files', 'الإشعارات': 'Notifications', 'الإعدادات': 'Settings',
            'تسجيل خروج': 'Logout', 'أحدث المدرسين': 'Recent Teachers', 'آخر الإشعارات': 'Recent Notifications',
            'إدارة المدرسين': 'Manage Teachers', 'إضافة مدرس': 'Add Teacher', 'الاسم': 'Name',
            'المادة': 'Subject', 'الصفوف': 'Classes', 'الإجراءات': 'Actions', 'حفظ': 'Save',
            'إدارة الطلاب': 'Manage Students', 'إضافة طالب': 'Add Student', 'الصف': 'Class',
            'إدارة الصفوف': 'Manage Classes', 'إضافة صف': 'Add Class', 'إضافة صف جديد': 'Add New Class',
            'إدارة المواد': 'Manage Subjects', 'إضافة مادة': 'Add Subject', 'إضافة مادة جديدة': 'Add New Subject',
            'الجدول الأسبوعي': 'Weekly Schedule', 'الحصة': 'Period',
            'الأحد': 'Sunday', 'الاثنين': 'Monday', 'الثلاثاء': 'Tuesday', 'الأربعاء': 'Wednesday', 'الخميس': 'Thursday',
            'عرض الدرجات': 'View Grades', 'كل الصفوف': 'All Classes',
            'تقارير الغياب': 'Attendance Reports', 'إدارة الملفات': 'Manage Files',
            'رفع ملف': 'Upload File', 'اختر ملف': 'Choose File', 'رفع': 'Upload',
            'اسم الملف': 'File name', 'إرسال إشعار': 'Send Notification', 'إرسال': 'Send',
            'جميع المستخدمين': 'All Users', 'عنوان الإشعار': 'Notification Title', 'نص الإشعار': 'Notification Text',
            'تغيير كلمة المرور': 'Change Password', 'كلمة المرور الجديدة': 'New Password',
            'تأكيد كلمة المرور': 'Confirm Password', 'تحديث كلمة المرور': 'Update Password',
            'الثيم': 'Theme', 'فاتح': 'Light', 'داكن': 'Dark', 'اللغة': 'Language',
            'الاسم الكامل': 'Full Name', 'اسم الصف (مثال: 7أ)': 'Class name (e.g. 7A)',
            'اسم المادة': 'Subject name', 'تم الحفظ بنجاح': 'Saved successfully',
            'تم الحذف': 'Deleted', 'الرجاء ملء الحقل': 'Please fill the field',
            'كلمة المرور الجديدة غير متطابقة': 'Passwords do not match',
            'كلمة المرور يجب أن تكون 6 أحرف على الأقل': 'Password must be at least 6 characters',
            'تم تغيير كلمة المرور بنجاح': 'Password changed successfully',
            'تم تطبيق الثيم الفاتح': 'Light theme applied',
            'تم تطبيق الثيم الداكن': 'Dark theme applied',
            'تم تغيير اللغة إلى العربية': 'Language changed to Arabic',
            'Language changed to English': 'Language changed to English',
            'تم إرسال الإشعار': 'Notification sent', 'تم رفع الملف': 'File uploaded',
            'تم حذف الملف': 'File deleted', 'تعديل': 'Edit', 'حذف': 'Delete', 'لا يوجد': 'None',
            'حاضر': 'Present', 'غائب': 'Absent', 'الآن': 'Now', 'الطالب': 'Student', 'الكل': 'All',
            'الرجاء ملء الحقل': 'Please fill the field', 'تم الحفظ بنجاح': 'Saved successfully',
            'تم الحذف': 'Deleted', 'جميع المستخدمين': 'All Users',
            'الصف موجود مسبقاً': 'Class already exists',
            'امتحان شهر أول': 'First Month Exam', 'امتحان شهر ثاني': 'Second Month Exam',
            'امتحان نصف السنة': 'Mid-Year Exam', 'امتحان شهر أول (ثاني)': 'Third Month Exam',
            'امتحان شهر ثاني (ثاني)': 'Fourth Month Exam', 'امتحان نهاية السنة': 'Final Exam',
        };

        // ===== دوال تسجيل الدخول =====
        const roleTitles = {
            student: 'تسجيل دخول الطالب', teacher: 'تسجيل دخول الاستاذ',
            parent: 'تسجيل دخول ولي الأمر', admin: 'تسجيل دخول المدير'
        };
        function showRole(role) {
            document.querySelectorAll('.tab-btn').forEach(btn => {
                btn.classList.remove('active'); btn.classList.add('bg-gray-100', 'text-gray-700');
            });
            const ab = document.getElementById('tab-' + role);
            ab.classList.add('active'); ab.classList.remove('bg-gray-100', 'text-gray-700');
            document.getElementById('form-title').textContent = roleTitles[role];
        }

        function handleLogin(event) {
            event.preventDefault();
            const role = document.querySelector('.tab-btn.active').id.replace('tab-', '');
            if (role === 'student') {
                document.getElementById('loginSection').classList.add('hidden');
                document.getElementById('studentSection').classList.remove('hidden');
                document.querySelector('.animated-bg').style.opacity = '0.3';
                document.body.classList.add('admin-body');
                studentRenderSubjects();
                studentRenderTodaySchedule();
                studentRenderTodos();
                studentRenderNotifications();
                studentRenderWeekTable();
            }
            else if (role === 'teacher') {
                document.getElementById('loginSection').classList.add('hidden');
                document.getElementById('teacherSection').classList.remove('hidden');
                document.querySelector('.animated-bg').style.opacity = '0.3';
                document.body.classList.add('admin-body');
                populateTeacherSubjects();
                renderTodaySchedule();
                renderRecentAssignments();
            }
            else if (role === 'parent') {
                showToast('قريباً - هذه الخاصية قيد التطوير');
            }
            else if (role === 'admin') {
                document.getElementById('loginSection').classList.add('hidden');
                document.getElementById('adminSection').classList.remove('hidden');
                document.querySelector('.animated-bg').style.opacity = '0.3';
                document.body.classList.add('admin-body');
                renderDashboard();
            }
        }

        function logout() {
            document.getElementById('adminSection').classList.add('hidden');
            document.getElementById('teacherSection').classList.add('hidden');
            document.getElementById('studentSection').classList.add('hidden');
            document.getElementById('loginSection').classList.remove('hidden');
            document.querySelector('.animated-bg').style.opacity = '1';
            document.body.classList.remove('admin-body');
            document.body.classList.remove('dark-mode');
        }

        // ===== دوال السايد بار =====
        function toggleSidebar() {
            document.querySelector('.sidebar').classList.toggle('active');
            document.querySelector('.sidebar-overlay').classList.toggle('active');
        }

        function showAdminPage(page) {
            document.querySelectorAll('.admin-page').forEach(p => p.classList.add('hidden'));
            document.getElementById('page-' + page).classList.remove('hidden');
            toggleSidebar();
            const renderers = {
                dashboard: renderDashboard, teachers: renderTeachers,
                admstudents: renderAdmStudents, classes: renderClasses,
                subjects: renderSubjects, schedule: renderAdminSchedule,
                admgrades: renderAdminGrades, admattendance: renderAdminAttendance,
                admfiles: renderAdmFiles, admnotifications: renderAdmNotifs,
            };
            if (renderers[page]) renderers[page]();
        }

        // ===== التوست =====
        function showToast(message) {
            const t = document.createElement('div');
            t.className = 'fixed bottom-6 left-1/2 transform -translate-x-1/2 bg-green-500 text-white px-6 py-3 rounded-xl shadow-lg z-5000 font-semibold';
            t.textContent = message; document.body.appendChild(t);
            setTimeout(() => t.remove(), 3000);
        }

        // ===== Dashboard =====
        function renderDashboard() {
            document.getElementById('statTeachers').textContent = schoolData.teachers.length;
            document.getElementById('statStudents').textContent = schoolData.students.length;
            document.getElementById('statClasses').textContent = schoolData.classes.length;
            document.getElementById('statSubjects').textContent = schoolData.subjects.length;
            const rt = document.getElementById('recentTeachers');
            const recentT = schoolData.teachers.slice(0, 4);
            if (recentT.length === 0) { rt.innerHTML = '<p class="text-gray-500 text-center py-4">' + tr('لا يوجد') + '</p>'; }
            else { rt.innerHTML = recentT.map(t => '<div class="flex items-center gap-3 p-3 hover:bg-gray-50 rounded-xl transition-colors"><div class="w-10 h-10 rounded-full bg-gradient-to-br from-green-500 to-green-700 flex items-center justify-center text-white text-sm font-bold">' + t.name[0] + '</div><div class="flex-1"><p class="text-sm font-semibold text-gray-800">' + t.name + '</p><p class="text-xs text-gray-500">' + t.subject + '</p></div></div>').join(''); }
            const rn = document.getElementById('recentNotifs');
            const recentN = schoolData.notifications.slice(0, 4);
            if (recentN.length === 0) { rn.innerHTML = '<p class="text-gray-500 text-center py-4">' + tr('لا يوجد') + '</p>'; }
            else { rn.innerHTML = recentN.map(n => '<div class="flex items-start gap-3 p-3 hover:bg-gray-50 rounded-xl transition-colors"><div class="w-10 h-10 rounded-full ' + n.bg + ' flex items-center justify-center shrink-0"><i class="fas ' + n.icon + ' ' + n.color + '"></i></div><div class="flex-1"><p class="text-sm font-semibold text-gray-800">' + n.title + '</p><p class="text-xs text-gray-500">' + n.desc + '</p></div><span class="text-xs text-gray-400">' + n.time + '</span></div>').join(''); }
        }

        // ===== إدارة المدرسين =====
        function renderTeachers() { /* ... */ }
        function showTeacherModal(data) { /* ... */ }
        function saveTeacher() { /* ... */ }
        function editTeacher(id) { /* ... */ }
        function deleteTeacher(id) { /* ... */ }

        // ===== إدارة الطلاب =====
        function renderAdmStudents() { /* ... */ }
        function showStudentModal(data) { /* ... */ }
        function saveStudent() { /* ... */ }
        function editStudent(id) { /* ... */ }
        function deleteStudent(id) { /* ... */ }

        // ===== إدارة الصفوف =====
        function renderClasses() { /* ... */ }
        function showClassModal() { document.getElementById('classModal').classList.add('active'); }
        function saveClass() { /* ... */ }
        function deleteClass(name) { /* ... */ }

        // ===== إدارة المواد =====
        function renderSubjects() { /* ... */ }
        function showSubjectModal() { document.getElementById('subjectModal').classList.add('active'); }
        function saveSubject() { /* ... */ }
        function deleteSubject(name) { /* ... */ }

        // ===== الجدول الأسبوعي =====
        function renderAdminSchedule() { /* ... */ }
        function populateSchFilters() { /* ... */ }

        // ===== عرض الدرجات =====
        function renderAdminGrades() { /* ... */ }

        // ===== تقارير الغياب =====
        function renderAdminAttendance() { /* ... */ }
        function populateAttFilters() { /* ... */ }

        // ===== إدارة الملفات =====
        function renderAdmFiles() { /* ... */ }
        function populateAdmFileFilters() { /* ... */ }
        function toggleAdmUpload() { document.getElementById('admUploadForm').classList.toggle('hidden'); }
        function admUploadFile() { /* ... */ }
        function admDeleteFile(id) { /* ... */ }

        document.addEventListener('DOMContentLoaded', function() {
            const af = document.getElementById('afUpload');
            if (af) { af.addEventListener('change', function() { document.getElementById('afFileName').textContent = this.files[0] ? this.files[0].name : ''; }); }
        });

        // ===== الإشعارات =====
        function renderAdmNotifs() { /* ... */ }
        function showAdmNotifModal() { document.getElementById('admNotifModal').classList.add('active'); }
        function admSendNotif() { /* ... */ }

        // ===== الإعدادات =====
        function showSettings() { document.getElementById('settingsModal').classList.add('active'); }
        function closeModal(id) { document.getElementById(id).classList.remove('active'); }
        function admChangePw(event) { /* ... */ }
        function admSetTheme(theme) { /* ... */ }
        function admSetLang(lang) { /* ... */ }
        function applyAdmTranslation(lang) { /* ... */ }

        // ===== Admin functions (simplified placeholder) =====
        function renderTeachers() {
            const tb = document.getElementById('teachersTbody');
            if (schoolData.teachers.length === 0) { tb.innerHTML = '<tr><td colspan="4" class="py-8 text-gray-500">' + tr('لا يوجد') + '</td></tr>'; return; }
            tb.innerHTML = schoolData.teachers.map(t => '<tr><td class="font-semibold">' + t.name + '</td><td><span class="badge badge-blue">' + t.subject + '</span></td><td>' + t.classes.map(c => '<span class="badge badge-green ml-1">' + c + '</span>').join('') + '</td><td><button onclick="editTeacher(' + t.id + ')" class="text-blue-600 hover:bg-blue-50 p-2 rounded-xl transition-colors ml-2"><i class="fas fa-edit"></i></button><button onclick="deleteTeacher(' + t.id + ')" class="text-red-600 hover:bg-red-50 p-2 rounded-xl transition-colors"><i class="fas fa-trash"></i></button></td></tr>').join('');
        }
        function showTeacherModal(data) {
            editingTeacherId = data ? data.id : null;
            document.getElementById('teacherModalTitle').textContent = data ? tr('تعديل') + ' ' + data.name : tr('إضافة مدرس');
            document.getElementById('tName').value = data ? data.name : '';
            const ts = document.getElementById('tSubject');
            ts.innerHTML = schoolData.subjects.map(s => '<option value="' + s + '" ' + (data && data.subject === s ? 'selected' : '') + '>' + s + '</option>').join('');
            const tc = document.getElementById('tClasses');
            tc.innerHTML = schoolData.classes.map(c => '<label class="flex items-center gap-2 p-2 rounded-xl hover:bg-gray-50 cursor-pointer"><input type="checkbox" value="' + c + '" ' + (data && data.classes.includes(c) ? 'checked' : '') + ' class="w-4 h-4 text-green-600"> <span class="text-sm">' + c + '</span></label>').join('');
            document.getElementById('teacherModal').classList.add('active');
        }
        function saveTeacher() {
            const name = document.getElementById('tName').value.trim();
            const subject = document.getElementById('tSubject').value;
            const classes = Array.from(document.querySelectorAll('#tClasses input:checked')).map(i => i.value);
            if (!name) { showToast(tr('الرجاء ملء الحقل')); return; }
            if (editingTeacherId) { const t = schoolData.teachers.find(x => x.id === editingTeacherId); if (t) { t.name = name; t.subject = subject; t.classes = classes; } }
            else { schoolData.teachers.push({ id: teacherIdCounter++, name, subject, classes }); }
            closeModal('teacherModal'); renderTeachers(); renderDashboard(); showToast(tr('تم الحفظ بنجاح'));
        }
        function editTeacher(id) { const t = schoolData.teachers.find(x => x.id === id); if (t) showTeacherModal(t); }
        function deleteTeacher(id) { if (!confirm('تأكيد حذف المدرس؟')) return; schoolData.teachers = schoolData.teachers.filter(x => x.id !== id); renderTeachers(); renderDashboard(); showToast(tr('تم الحذف')); }

        function renderAdmStudents() {
            const tb = document.getElementById('admStudentsTbody');
            if (schoolData.students.length === 0) { tb.innerHTML = '<tr><td colspan="3" class="py-8 text-gray-500">' + tr('لا يوجد') + '</td></tr>'; return; }
            tb.innerHTML = schoolData.students.map(s => '<tr><td><div class="flex items-center gap-2"><div class="w-8 h-8 rounded-full bg-gradient-to-br from-purple-500 to-purple-700 flex items-center justify-center text-white text-xs font-bold">' + s.avatar + '</div><span class="font-semibold">' + s.name + '</span></div></td><td>' + s.class + '</td><td><button onclick="editStudent(' + s.id + ')" class="text-blue-600 hover:bg-blue-50 p-2 rounded-xl transition-colors ml-2"><i class="fas fa-edit"></i></button><button onclick="deleteStudent(' + s.id + ')" class="text-red-600 hover:bg-red-50 p-2 rounded-xl transition-colors"><i class="fas fa-trash"></i></button></td></tr>').join('');
        }
        function showStudentModal(data) {
            editingStudentId = data ? data.id : null;
            document.getElementById('studentModalTitle').textContent = data ? tr('تعديل') + ' ' + data.name : tr('إضافة طالب');
            document.getElementById('sName').value = data ? data.name : '';
            const ss = document.getElementById('sClass');
            ss.innerHTML = schoolData.classes.map(c => '<option value="' + c + '" ' + (data && data.class === c ? 'selected' : '') + '>' + c + '</option>').join('');
            document.getElementById('studentModal').classList.add('active');
        }
        function saveStudent() {
            const name = document.getElementById('sName').value.trim(); const cls = document.getElementById('sClass').value;
            if (!name) { showToast(tr('الرجاء ملء الحقل')); return; }
            if (editingStudentId) { const s = schoolData.students.find(x => x.id === editingStudentId); if (s) { s.name = name; s.class = cls; s.avatar = name[0]; } }
            else { schoolData.students.push({ id: studentIdCounter++, name, class: cls, avatar: name[0] }); }
            closeModal('studentModal'); renderAdmStudents(); renderDashboard(); showToast(tr('تم الحفظ بنجاح'));
        }
        function editStudent(id) { const s = schoolData.students.find(x => x.id === id); if (s) showStudentModal(s); }
        function deleteStudent(id) { if (!confirm('تأكيد حذف الطالب؟')) return; schoolData.students = schoolData.students.filter(x => x.id !== id); renderAdmStudents(); renderDashboard(); showToast(tr('تم الحذف')); }

        function renderClasses() {
            const grid = document.getElementById('classesGrid');
            if (schoolData.classes.length === 0) { grid.innerHTML = '<div class="col-span-full text-center py-8 text-gray-500">' + tr('لا يوجد') + '</div>'; return; }
            grid.innerHTML = schoolData.classes.map(c => { const count = schoolData.students.filter(s => s.class === c).length; const teachers = schoolData.teachers.filter(t => t.classes.includes(c)).map(t => t.name).join('، '); return '<div class="bg-white rounded-2xl p-6 shadow-lg"><div class="flex justify-between items-start mb-4"><div><h4 class="text-xl font-bold text-gray-800">' + c + '</h4><p class="text-sm text-gray-500 mt-1">' + count + ' ' + tr('الطلاب') + '</p></div><button onclick="deleteClass(\'' + c + '\')" class="text-red-500 hover:bg-red-50 p-2 rounded-xl transition-colors"><i class="fas fa-trash"></i></button></div><div class="text-sm text-gray-600">' + (teachers || '<span class="text-gray-400">' + tr('لا يوجد') + '</span>') + '</div></div>'; }).join('');
        }
        function saveClass() {
            const name = document.getElementById('cName').value.trim();
            if (!name) { showToast(tr('الرجاء ملء الحقل')); return; } if (schoolData.classes.includes(name)) { showToast('الصف موجود مسبقاً'); return; }
            schoolData.classes.push(name); closeModal('classModal'); document.getElementById('cName').value = ''; renderClasses(); renderDashboard(); showToast(tr('تم الحفظ بنجاح'));
        }
        function deleteClass(name) { if (!confirm('تأكيد حذف الصف ' + name + '؟')) return; schoolData.classes = schoolData.classes.filter(c => c !== name); renderClasses(); renderDashboard(); showToast(tr('تم الحذف')); }

        function renderSubjects() {
            const grid = document.getElementById('subjectsGrid');
            if (schoolData.subjects.length === 0) { grid.innerHTML = '<div class="col-span-full text-center py-8 text-gray-500">' + tr('لا يوجد') + '</div>'; return; }
            grid.innerHTML = schoolData.subjects.map(s => '<div class="bg-white rounded-2xl p-5 shadow-lg flex items-center justify-between"><div class="flex items-center gap-3"><div class="w-10 h-10 rounded-xl bg-teal-100 flex items-center justify-center"><i class="fas fa-book text-teal-600"></i></div><span class="font-bold text-gray-800">' + s + '</span></div><button onclick="deleteSubject(\'' + s + '\')" class="text-red-500 hover:bg-red-50 p-2 rounded-xl transition-colors"><i class="fas fa-trash"></i></button></div>').join('');
        }
        function saveSubject() {
            const name = document.getElementById('subjName').value.trim();
            if (!name) { showToast(tr('الرجاء ملء الحقل')); return; } if (schoolData.subjects.includes(name)) { showToast('المادة موجودة مسبقاً'); return; }
            schoolData.subjects.push(name); closeModal('subjectModal'); document.getElementById('subjName').value = ''; renderSubjects(); renderDashboard(); showToast(tr('تم الحفظ بنجاح'));
        }
        function deleteSubject(name) { if (!confirm('تأكيد حذف المادة ' + name + '؟')) return; schoolData.subjects = schoolData.subjects.filter(s => s !== name); renderSubjects(); renderDashboard(); showToast(tr('تم الحذف')); }

        function renderAdminSchedule() {
            const cls = document.getElementById('schClass').value; const tid = parseInt(document.getElementById('schTeacher').value) || 0;
            const tb = document.getElementById('scheduleTbody');
            const filtered = schoolData.schedule.filter(e => (!cls || e.class === cls) && (!tid || e.teacher === tid));
            tb.innerHTML = schoolData.periodTimes.map((time, pi) => '<tr><td class="font-bold text-gray-600 text-sm">' + time + '</td>' + [0, 1, 2, 3, 4].map(d => { const e = filtered.find(x => x.day === d && x.period === pi); const teacher = e ? schoolData.teachers.find(t => t.id === e.teacher) : null; return '<td class="text-sm">' + (e ? '<div class="badge badge-blue">' + e.subject + '</div><div class="text-xs text-gray-500 mt-1">' + (teacher ? teacher.name : '') + ' - ' + e.class + '</div>' : '<span class="text-gray-300">-</span>') + '</td>'; }).join('') + '</tr>').join('');
            populateSchFilters();
        }
        function populateSchFilters() {
            const sc = document.getElementById('schClass'); if (sc.options.length === 0) { sc.innerHTML = '<option value="">' + tr('كل الصفوف') + '</option>' + schoolData.classes.map(c => '<option value="' + c + '">' + c + '</option>').join(''); }
            const st = document.getElementById('schTeacher'); if (st.options.length === 0) { st.innerHTML = '<option value="">' + tr('الكل') + '</option>' + schoolData.teachers.map(t => '<option value="' + t.id + '">' + t.name + '</option>').join(''); }
        }

        function renderAdminGrades() {
            const sub = document.getElementById('agSubject').value; const cls = document.getElementById('agClass').value;
            let filtered = schoolData.students; if (cls !== 'all') filtered = filtered.filter(s => s.class === cls);
            const container = document.getElementById('adminGradesList');
            if (filtered.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500">' + tr('لا يوجد') + '</div>'; return; }
            const data = schoolData.gradeData[sub] || {};
            container.innerHTML = '<table class="admin-tbl"><thead><tr><th>' + tr('الطالب') + '</th><th>' + tr('الصف') + '</th>' + schoolData.gradePeriods.map(p => '<th class="text-xs">' + tr(p.label) + '<br><span class="text-gray-400 font-normal">/' + p.total + '</span></th>').join('') + '</tr></thead><tbody>' + filtered.map(s => { const sd = data[s.id] || {}; return '<tr><td><div class="flex items-center gap-2"><div class="w-7 h-7 rounded-full bg-gradient-to-br from-blue-500 to-blue-700 flex items-center justify-center text-white text-xs font-bold">' + s.avatar + '</div><span class="font-semibold text-sm">' + s.name + '</span></div></td><td class="text-gray-500 text-xs">' + s.class + '</td>' + schoolData.gradePeriods.map(p => '<td class="text-sm font-semibold ' + ((sd[p.key] || 0) < 50 ? 'text-red-500' : 'text-green-600') + '">' + (sd[p.key] || 0) + '</td>').join('') + '</tr>'; }).join('') + '</tbody></table>';
            const gs = document.getElementById('agSubject'); if (gs.options.length === 0) { gs.innerHTML = schoolData.subjects.map(s => '<option value="' + s + '">' + s + '</option>').join(''); }
        }

        function renderAdminAttendance() {
            populateAttFilters(); const sub = document.getElementById('aaSubject').value; const cls = document.getElementById('aaClass').value; const date = document.getElementById('aaDate').value;
            if (!sub || !cls || !date) return; if (!schoolData.attendanceData[sub]) schoolData.attendanceData[sub] = {}; if (!schoolData.attendanceData[sub][cls]) schoolData.attendanceData[sub][cls] = {};
            if (!schoolData.attendanceData[sub][cls][date]) { schoolData.attendanceData[sub][cls][date] = {}; schoolData.students.filter(s => s.class === cls).forEach(s => { schoolData.attendanceData[sub][cls][date][s.id] = true; }); }
            const records = schoolData.attendanceData[sub][cls][date]; const classStudents = schoolData.students.filter(s => s.class === cls); const container = document.getElementById('adminAttList');
            if (classStudents.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500">' + tr('لا يوجد') + '</div>'; return; }
            const present = classStudents.filter(s => records[s.id]).length; const absent = classStudents.length - present;
            container.innerHTML = '<div class="flex gap-4 mb-4 flex-wrap"><div class="badge badge-green text-sm px-4 py-2">' + tr('حاضر') + ': ' + present + '</div><div class="badge badge-red text-sm px-4 py-2">' + tr('غائب') + ': ' + absent + '</div></div>' + classStudents.map(s => '<div class="flex items-center gap-4 p-3 rounded-xl hover:bg-gray-50 transition-colors"><div class="w-10 h-10 rounded-full bg-gradient-to-br from-blue-500 to-blue-700 flex items-center justify-center text-white text-sm font-bold">' + s.avatar + '</div><div class="flex-1"><p class="font-semibold text-gray-800">' + s.name + '</p></div><span class="px-4 py-2 rounded-xl font-semibold text-sm ' + (records[s.id] ? 'bg-green-100 text-green-600' : 'bg-red-100 text-red-600') + '">' + (records[s.id] ? tr('حاضر') : tr('غائب')) + '</span></div>').join('');
            populateAttFilters();
        }
        function populateAttFilters() {
            const as = document.getElementById('aaSubject'); if (as.options.length === 0) { as.innerHTML = schoolData.subjects.map(s => '<option value="' + s + '">' + s + '</option>').join(''); }
            const ac = document.getElementById('aaClass'); if (ac.options.length === 0) { ac.innerHTML = schoolData.classes.map(c => '<option value="' + c + '">' + c + '</option>').join(''); }
            const ad = document.getElementById('aaDate'); if (!ad.value) { ad.value = new Date().toISOString().split('T')[0]; }
        }

        function renderAdmFiles() {
            const container = document.getElementById('admFilesList');
            if (schoolData.files.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-folder-open text-4xl mb-3"></i><p>' + tr('لا يوجد') + '</p></div>'; return; }
            const grouped = {}; schoolData.files.forEach(f => { const k = f.subject + ' - ' + f.class; if (!grouped[k]) grouped[k] = []; grouped[k].push(f); });
            container.innerHTML = Object.entries(grouped).map(([key, files]) => '<div class="mb-4"><h4 class="font-bold text-gray-700 mb-2 flex items-center gap-2"><i class="fas fa-folder text-cyan-500"></i>' + key + '</h4>' + files.map(f => '<div class="flex items-center gap-3 p-3 bg-gray-50 rounded-xl mb-2 hover:bg-gray-100 transition-colors"><i class="fas fa-file-pdf text-red-500"></i><span class="text-sm text-gray-700 font-medium flex-1">' + f.title + '</span><span class="text-xs text-gray-400">' + f.file + '</span><button onclick="admDeleteFile(' + f.id + ')" class="text-gray-400 hover:text-red-500 p-1"><i class="fas fa-trash"></i></button></div>').join('') + '</div>').join('');
            populateAdmFileFilters();
        }
        function populateAdmFileFilters() { const fs = document.getElementById('afSubject'); if (fs.options.length === 0) { fs.innerHTML = schoolData.subjects.map(s => '<option value="' + s + '">' + s + '</option>').join(''); } const fc = document.getElementById('afClass'); if (fc.options.length === 0) { fc.innerHTML = schoolData.classes.map(c => '<option value="' + c + '">' + c + '</option>').join(''); } }
        function admUploadFile() {
            const sub = document.getElementById('afSubject').value; const cls = document.getElementById('afClass').value; const title = document.getElementById('afTitle').value.trim(); const fi = document.getElementById('afUpload'); const fn = fi.files[0] ? fi.files[0].name : 'ملف.pdf';
            if (!title) { showToast(tr('الرجاء ملء الحقل')); return; } schoolData.files.push({ id: fileIdCounter++, subject: sub, class: cls, title, file: fn }); document.getElementById('afTitle').value = ''; fi.value = ''; document.getElementById('afFileName').textContent = ''; document.getElementById('admUploadForm').classList.add('hidden'); renderAdmFiles(); showToast(tr('تم رفع الملف'));
        }
        function admDeleteFile(id) { schoolData.files = schoolData.files.filter(f => f.id !== id); renderAdmFiles(); showToast(tr('تم حذف الملف')); }

        function renderAdmNotifs() {
            const container = document.getElementById('admNotifList');
            if (schoolData.notifications.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-bell text-4xl mb-3"></i><p>' + tr('لا يوجد') + '</p></div>'; return; }
            container.innerHTML = schoolData.notifications.map(n => '<div class="flex items-start gap-4 p-4 rounded-2xl bg-gray-50 hover:bg-gray-100 transition-colors mb-2"><div class="w-10 h-10 rounded-full ' + n.bg + ' flex items-center justify-center shrink-0"><i class="fas ' + n.icon + ' ' + n.color + '"></i></div><div class="flex-1"><p class="text-sm font-semibold text-gray-800">' + n.title + '</p><p class="text-xs text-gray-500">' + n.desc + '</p></div><span class="text-xs text-gray-400">' + n.time + '</span></div>').join('');
        }
        function admSendNotif() {
            const target = document.getElementById('anTarget').value; const title = document.getElementById('anTitle').value.trim(); const desc = document.getElementById('anDesc').value.trim(); if (!title || !desc) { showToast(tr('الرجاء ملء الحقل')); return; }
            const labels = { all: tr('جميع المستخدمين'), teachers: tr('المدرسين'), students: tr('الطلاب') }; schoolData.notifications.unshift({ title, desc: desc + ' (' + labels[target] + ')', time: tr('الآن'), icon: 'fa-bullhorn', color: 'text-yellow-600', bg: 'bg-yellow-100' }); document.getElementById('anTitle').value = ''; document.getElementById('anDesc').value = ''; closeModal('admNotifModal'); renderAdmNotifs(); renderDashboard(); showToast(tr('تم إرسال الإشعار'));
        }

        function admChangePw(event) { event.preventDefault(); const np = document.getElementById('admNewPass').value; const cp = document.getElementById('admConfirmPass').value; if (np !== cp) { showToast(tr('كلمة المرور الجديدة غير متطابقة')); return; } if (np.length < 6) { showToast(tr('كلمة المرور يجب أن تكون 6 أحرف على الأقل')); return; } showToast(tr('تم تغيير كلمة المرور بنجاح')); document.getElementById('admNewPass').value = ''; document.getElementById('admConfirmPass').value = ''; }
        function admSetTheme(theme) { if (theme === 'dark') { document.body.classList.add('dark-mode'); document.getElementById('admThemeLight').classList.remove('border-blue-500'); document.getElementById('admThemeDark').classList.add('border-blue-500'); showToast(tr('تم تطبيق الثيم الداكن')); } else { document.body.classList.remove('dark-mode'); document.getElementById('admThemeDark').classList.remove('border-blue-500'); document.getElementById('admThemeLight').classList.add('border-blue-500'); showToast(tr('تم تطبيق الثيم الفاتح')); } }
        function admSetLang(lang) {
            currentLang = lang;
            if (lang === 'en') { document.documentElement.lang = 'en'; document.documentElement.dir = 'ltr'; document.getElementById('admLangAr').classList.remove('border-green-500'); document.getElementById('admLangEn').classList.add('border-green-500'); document.title = 'Smart Education Lighthouse'; applyAdmTranslation('en'); showToast('Language changed to English'); }
            else { document.documentElement.lang = 'ar'; document.documentElement.dir = 'rtl'; document.getElementById('admLangEn').classList.remove('border-green-500'); document.getElementById('admLangAr').classList.add('border-green-500'); document.title = 'منارة التعليم الذكي - نظام أتمتة المدارس'; applyAdmTranslation('ar'); showToast(tr('تم تغيير اللغة إلى العربية')); }
            const page = document.querySelector('.admin-page:not(.hidden)'); if (page) { const id = page.id.replace('page-', ''); const renderers = { dashboard: renderDashboard, teachers: renderTeachers, admstudents: renderAdmStudents, classes: renderClasses, subjects: renderSubjects, schedule: renderAdminSchedule, admgrades: renderAdminGrades, admattendance: renderAdminAttendance, admfiles: renderAdmFiles, admnotifications: renderAdmNotifs, }; if (renderers[id]) renderers[id](); }
        }
        function applyAdmTranslation(lang) {
            document.querySelectorAll('[data-i18n]').forEach(el => { const key = el.getAttribute('data-i18n'); el.textContent = lang === 'ar' ? key : (trEn[key] || key); });
            document.querySelectorAll('[data-i18n-placeholder]').forEach(el => { const key = el.getAttribute('data-i18n-placeholder'); el.placeholder = lang === 'ar' ? key : (trEn[key] || key); });
            document.querySelectorAll('[data-i18n-option]').forEach(el => { const key = el.getAttribute('data-i18n-option'); el.textContent = lang === 'ar' ? key : (trEn[key] || key); });
        }

        // ===== Teacher JavaScript =====
        const teacherInfo = { name: 'أحمد سعيد', subject: 'الرياضيات', classes: ['5أ', '5ب', '6أ'] };
        function populateTeacherSubjects() {
            const subs = [teacherInfo.subject];
            ['gradeSubject', 'attSubject', 'fileSubject', 'assignSubject'].forEach(id => {
                const sel = document.getElementById(id);
                if (sel) { sel.innerHTML = subs.map(s => '<option value="' + s + '">' + s + '</option>').join(''); }
            });
        }
        const teacherStudents = [
            { id: 1, name: 'أحمد محمد', class: '5أ', grade: 95, attendance: 2, avatar: 'أ' },
            { id: 2, name: 'سارة خالد', class: '5أ', grade: 88, attendance: 0, avatar: 'س' },
            { id: 3, name: 'محمد علي', class: '5أ', grade: 72, attendance: 4, avatar: 'م' },
            { id: 4, name: 'نورة أحمد', class: '5ب', grade: 91, attendance: 1, avatar: 'ن' },
            { id: 5, name: 'يوسف عمر', class: '5ب', grade: 65, attendance: 5, avatar: 'ي' },
            { id: 6, name: 'لمى سامي', class: '5ب', grade: 97, attendance: 0, avatar: 'ل' },
            { id: 7, name: 'عبدالله فهد', class: '6أ', grade: 82, attendance: 3, avatar: 'ع' },
            { id: 8, name: 'رنا ناصر', class: '6أ', grade: 78, attendance: 2, avatar: 'ر' },
            { id: 9, name: 'عمر حسن', class: '6أ', grade: 93, attendance: 1, avatar: 'ع' },
        ];
        const teacherSchedule = [
            { day: 0, periods: ['8:00 - 8:45', '9:00 - 9:45', '10:00 - 10:45', '11:00 - 11:45'], classes: ['5أ', '5ب', '-', '6أ'] },
            { day: 1, periods: ['8:00 - 8:45', '9:00 - 9:45', '10:00 - 10:45', '11:00 - 11:45'], classes: ['5ب', '-', '5أ', '-'] },
            { day: 2, periods: ['8:00 - 8:45', '9:00 - 9:45', '10:00 - 10:45', '11:00 - 11:45'], classes: ['6أ', '5أ', '-', '5ب'] },
            { day: 3, periods: ['8:00 - 8:45', '9:00 - 9:45', '10:00 - 10:45', '11:00 - 11:45'], classes: ['-', '5ب', '6أ', '5أ'] },
            { day: 4, periods: ['8:00 - 8:45', '9:00 - 9:45', '10:00 - 10:45', '11:00 - 11:45'], classes: ['5أ', '6أ', '5ب', '-'] },
        ];
        const teacherWeekSchedule = [
            { period: '1', subjects: ['الرياضيات', 'العربية', 'التاريخ', 'الرياضيات', 'الإنجليزية'] },
            { period: '2', subjects: ['العلوم', 'الإنجليزية', 'الجغرافيا', 'العلوم', 'العربية'] },
            { period: '3', subjects: ['العربية', 'الرياضيات', 'العلوم', 'التاريخ', 'الرياضيات'] },
            { period: '4', subjects: ['الإنجليزية', 'العلوم', 'الرياضيات', 'العربية', 'العلوم'] },
        ];
        let teacherAssignments = [
            { id: 1, subject: 'الرياضيات', title: 'حل تمارين صفحة 45', desc: 'حل التمارين من 1 إلى 10', class: '5أ', deadline: '2026-05-20', file: '', date: '15 مايو' },
            { id: 2, subject: 'الرياضيات', title: 'مشروع النهايات', desc: 'بحث عن تطبيقات النهايات', class: '6أ', deadline: '2026-05-25', file: 'مشروع_النهايات.pdf', date: '14 مايو' },
            { id: 3, subject: 'الرياضيات', title: 'تمارين اضافية', desc: 'تمارين للمتفوقين', class: '5ب', deadline: '2026-05-22', file: '', date: '13 مايو' },
        ];
        let teacherMessagesData = [
            { id: 1, student: 'أحمد محمد', text: 'استاذ، ممكن توضيح التمرين 5؟', time: '10:30 ص', direction: 'received' },
            { id: 2, student: 'أحمد محمد', text: 'بالطبع، التمرين 5 يعتمد على قانون فيثاغورس', time: '10:35 ص', direction: 'sent' },
            { id: 3, student: 'سارة خالد', text: 'شكراً استاذ على الشرح', time: 'الأمس', direction: 'received' },
            { id: 4, student: 'سارة خالد', text: 'عفواً، دائماً موجودة', time: 'الأمس', direction: 'sent' },
        ];
        let teacherNotifs = [
            { title: 'واجب جديد', desc: 'أحمد محمد سلم واجب الرياضيات', time: 'منذ ساعة', icon: 'fa-file-alt', color: 'text-blue-600', bg: 'bg-blue-100' },
            { title: 'غياب', desc: 'محمد علي غائب اليوم', time: 'منذ ساعتين', icon: 'fa-user-times', color: 'text-red-600', bg: 'bg-red-100' },
            { title: 'استفسار', desc: 'رسالة جديدة من سارة خالد', time: 'منذ 3 ساعات', icon: 'fa-envelope', color: 'text-green-600', bg: 'bg-green-100' },
        ];
        let teacherAttendanceData = {};
        function getAttendance(subject, classId, date) {
            if (!teacherAttendanceData[subject]) teacherAttendanceData[subject] = {};
            if (!teacherAttendanceData[subject][classId]) teacherAttendanceData[subject][classId] = {};
            if (!teacherAttendanceData[subject][classId][date]) { teacherAttendanceData[subject][classId][date] = {}; teacherStudents.filter(s => s.class === classId).forEach(s => { teacherAttendanceData[subject][classId][date][s.id] = true; }); }
            return teacherAttendanceData[subject][classId][date];
        }
        let teacherFilesData = [
            { id: 1, subject: 'الرياضيات', class: '5أ', title: 'تمارين الفصل الرابع', file: 'تمارين_الرياضيات.pdf' },
            { id: 2, subject: 'الرياضيات', class: '6أ', title: 'نظرية فيثاغورس', file: 'نظرية_فيثاغورس.pdf' },
            { id: 3, subject: 'الرياضيات', class: '5ب', title: 'جدول الضرب', file: 'جدول_الضرب.pdf' },
        ];
        function showPage(page) {
            document.querySelectorAll('.page-content').forEach(p => p.classList.add('hidden'));
            document.getElementById('page-' + page).classList.remove('hidden');
            toggleSidebar();
            if (page === 'students') renderStudents(); else if (page === 'assignments') renderAssignments(); else if (page === 'messages') { populateStudentSelect(); loadStudentConversation(); } else if (page === 'grades') renderGrades(); else if (page === 'attendance') { const d = new Date(); document.getElementById('attDate').value = d.toISOString().split('T')[0]; renderAttendance(); } else if (page === 'files') renderFiles();
        }
        let teacherCurrentDayIndex = new Date().getDay();
        function renderTodaySchedule() {
            const day = teacherCurrentDayIndex; const dayName = currentLang === 'en' ? dayNamesEn[day] : dayNames[day];
            const schedule = teacherSchedule.find(s => s.day === day); document.getElementById('todayName').textContent = dayName;
            const today = new Date(); const diff = day - today.getDay(); const targetDate = new Date(today); targetDate.setDate(today.getDate() + diff);
            document.getElementById('todayDate').textContent = targetDate.toLocaleDateString(currentLang === 'en' ? 'en-US' : 'ar-SA', { day: 'numeric', month: 'long', year: 'numeric' });
            const container = document.getElementById('todaySchedule');
            if (!schedule || schedule.classes.every(c => c === '-')) { container.innerHTML = '<div class="schedule-item"><p class="text-gray-500">' + tr('لا توجد حصص') + '</p></div>'; return; }
            container.innerHTML = schedule.periods.map((p, i) => '<div class="schedule-item"><span class="time-badge">' + p + '</span><div><p class="font-semibold text-gray-800">' + (schedule.classes[i] !== '-' ? tr('الصف') + ' ' + schedule.classes[i] : 'فراغ') + '</p><p class="text-sm text-gray-500">' + (schedule.classes[i] !== '-' ? 'الرياضيات' : '') + '</p></div></div>').join('');
        }
        function changeScheduleDay(delta) {
            let newDay = teacherCurrentDayIndex + delta; if (newDay < 0) newDay = 6; else if (newDay > 6) newDay = 0;
            if (newDay === 5 || newDay === 6) { showToast(tr('لا توجد حصص في عطلة نهاية الأسبوع')); return; }
            teacherCurrentDayIndex = newDay; renderTodaySchedule();
        }
        function renderWeekTable() {
            document.getElementById('weekTableBody').innerHTML = teacherWeekSchedule.map(row => '<tr class="border-b border-gray-100"><td class="p-3 font-bold text-gray-600 text-sm">' + row.period + '</td>' + row.subjects.map(sub => '<td class="p-3 text-sm">' + (sub === 'الرياضيات' ? '<span class="bg-blue-100 text-blue-700 px-3 py-1.5 rounded-full text-xs font-semibold">' + sub + '</span>' : '<span class="text-gray-300">-</span>') + '</td>').join('') + '</tr>').join('');
        }
        function renderStudents() {
            const search = document.getElementById('studentSearch').value; const classF = document.getElementById('classFilter').value;
            let filtered = teacherStudents; if (search) filtered = filtered.filter(s => s.name.includes(search)); if (classF !== 'all') filtered = filtered.filter(s => s.class === classF);
            const container = document.getElementById('studentsList');
            if (filtered.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-search text-4xl mb-3"></i><p>' + tr('لا يوجد طلاب') + '</p></div>'; return; }
            container.innerHTML = filtered.map(s => '<div class="student-row flex items-center gap-4"><div class="w-10 h-10 rounded-full bg-gradient-to-br from-blue-500 to-blue-700 flex items-center justify-center text-white text-sm font-bold">' + s.avatar + '</div><div class="flex-1 min-w-0"><p class="font-semibold text-gray-800">' + s.name + '</p><p class="text-xs text-gray-500">' + tr('الصف') + ' ' + s.class + '</p></div><div class="text-center px-3"><p class="font-bold ' + (s.attendance > 2 ? 'text-red-500' : 'text-green-500') + '">' + s.attendance + '</p><p class="text-xs text-gray-500">' + tr('غياب') + '</p></div><button onclick="showStudentMsg(\'' + s.name + '\')" class="p-2 text-teal-500 hover:bg-teal-50 rounded-xl transition-colors"><i class="fas fa-comment"></i></button></div>').join('');
        }
        function filterStudents() { renderStudents(); }
        function showStudentMsg(name) { document.getElementById('msgStudentSelect').value = name; showPage('messages'); }
        function renderAssignments() {
            const container = document.getElementById('assignmentsList');
            if (teacherAssignments.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-file-alt text-4xl mb-3"></i><p>' + tr('لا توجد واجبات') + '</p></div>'; return; }
            container.innerHTML = teacherAssignments.map(a => '<div class="flex items-center gap-3 p-4 bg-gray-50 rounded-xl"><div class="w-10 h-10 rounded-lg bg-orange-100 flex items-center justify-center"><i class="fas fa-file-alt text-orange-600"></i></div><div class="flex-1"><p class="font-semibold text-gray-800">' + a.title + '</p><p class="text-xs text-gray-500">' + a.subject + ' - ' + tr('الصف') + ' ' + a.class + (a.deadline ? ' - ' + tr('تسليم') + ': ' + a.deadline : '') + '</p></div><span class="text-xs text-gray-400">' + a.date + '</span></div>').join('');
        }
        function showAddAssignment() { document.getElementById('addAssignmentForm').classList.toggle('hidden'); }
        function addAssignment() {
            const subject = document.getElementById('assignSubject').value; const cls = document.getElementById('assignClass').value; const title = document.getElementById('assignTitle').value; const desc = document.getElementById('assignDesc').value; const deadline = document.getElementById('assignDeadline').value; const fi = document.getElementById('assignFile'); const fn = fi.files[0] ? fi.files[0].name : '';
            if (!title.trim()) { showToast(tr('الرجاء إدخال عنوان الواجب')); return; }
            teacherAssignments.unshift({ id: Date.now(), subject, title, desc, class: cls, deadline, file: fn, date: new Date().toLocaleDateString(currentLang === 'en' ? 'en-US' : 'ar-SA', { day: 'numeric', month: 'long' }) });
            document.getElementById('assignTitle').value = ''; document.getElementById('assignDesc').value = ''; document.getElementById('assignDeadline').value = ''; fi.value = ''; document.getElementById('assignFileName').textContent = ''; document.getElementById('addAssignmentForm').classList.add('hidden'); renderAssignments(); renderRecentAssignments(); showToast(tr('تم نشر الواجب بنجاح!'));
        }
        function renderRecentAssignments() {
            const container = document.getElementById('recentAssignments'); const recent = teacherAssignments.slice(0, 4);
            if (recent.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><p>' + tr('لا توجد واجبات') + '</p></div>'; return; }
            container.innerHTML = recent.map(a => '<div class="flex items-center gap-3 p-3 hover:bg-gray-50 rounded-xl transition-colors"><div class="w-10 h-10 rounded-lg bg-orange-100 flex items-center justify-center"><i class="fas fa-file-alt text-orange-600"></i></div><div class="flex-1"><p class="text-sm font-semibold text-gray-800">' + a.title + '</p><p class="text-xs text-gray-500">' + tr('الصف') + ' ' + a.class + ' - ' + a.date + '</p></div></div>').join('');
        }
        function populateStudentSelect() {
            const sel = document.getElementById('msgStudentSelect'); const current = sel.value; const names = [...new Set(teacherStudents.map(s => s.name))]; sel.innerHTML = '<option value="">' + tr('اختر الطالب...') + '</option>' + names.map(n => '<option value="' + n + '" ' + (n === current ? 'selected' : '') + '>' + n + '</option>').join('');
        }
        function loadStudentConversation() {
            const student = document.getElementById('msgStudentSelect').value; const container = document.getElementById('conversationList');
            if (!student) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-comment-dots text-4xl mb-3"></i><p>' + tr('اختر طالباً لعرض المحادثة') + '</p></div>'; return; }
            const conv = teacherMessagesData.filter(m => m.student === student);
            if (conv.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-inbox text-4xl mb-3"></i><p>' + tr('لا توجد رسائل سابقة') + '</p></div>'; return; }
            container.innerHTML = conv.map(m => '<div class="flex ' + (m.direction === 'sent' ? 'justify-start' : 'justify-end') + '"><div class="msg-bubble ' + (m.direction === 'sent' ? 'msg-sent' : 'msg-received') + '"><p class="text-sm">' + m.text + '</p><p class="text-xs mt-1 ' + (m.direction === 'sent' ? 'text-blue-200' : 'text-gray-400') + '">' + m.time + '</p></div></div>').join('');
        }
        function sendStudentMessage(event) { event.preventDefault(); const student = document.getElementById('msgStudentSelect').value; const text = document.getElementById('msgText').value; if (!student) { showToast(tr('الرجاء اختيار الطالب')); return; } if (!text.trim()) { showToast(tr('الرجاء كتابة رسالة')); return; } teacherMessagesData.push({ id: Date.now(), student, text, time: new Date().toLocaleTimeString(currentLang === 'en' ? 'en-US' : 'ar-SA', { hour: '2-digit', minute: '2-digit' }), direction: 'sent' }); document.getElementById('msgText').value = ''; loadStudentConversation(); showToast(tr('تم إرسال الرسالة إلى') + ' ' + student); }
        function showTeacherWeekModal() { document.getElementById('teacherWeekModal').classList.add('active'); renderWeekTable(); }
        function closeTeacherWeekModal() { document.getElementById('teacherWeekModal').classList.remove('active'); }
        function showTeacherNotifModal() {
            document.getElementById('teacherNotifModal').classList.add('active');
            document.getElementById('fullNotifList').innerHTML = teacherNotifs.map(n => '<div class="flex items-start gap-4 p-4 rounded-2xl bg-gray-50 hover:bg-gray-100 transition-colors"><div class="w-10 h-10 rounded-full ' + n.bg + ' flex items-center justify-center shrink-0"><i class="fas ' + n.icon + ' ' + n.color + '"></i></div><div class="flex-1"><p class="text-sm font-semibold text-gray-800">' + n.title + '</p><p class="text-xs text-gray-500">' + n.desc + '</p></div><span class="text-xs text-gray-400">' + n.time + '</span></div>').join('');
        }
        function closeTeacherNotifModal() { document.getElementById('teacherNotifModal').classList.remove('active'); }
        const gradePeriods = [
            { key: 'firstMonth', label: 'امتحان شهر أول', total: 100 }, { key: 'secondMonth', label: 'امتحان شهر ثاني', total: 100 },
            { key: 'midYear', label: 'امتحان نصف السنة', total: 100 }, { key: 'thirdMonth', label: 'امتحان شهر أول (ثاني)', total: 100 },
            { key: 'fourthMonth', label: 'امتحان شهر ثاني (ثاني)', total: 100 }, { key: 'finalExam', label: 'امتحان نهاية السنة', total: 100 },
        ];
        let teacherGradeData = {};
        [teacherInfo.subject].forEach(sub => { teacherGradeData[sub] = {}; teacherStudents.forEach(s => { teacherGradeData[sub][s.id] = {}; gradePeriods.forEach(p => { teacherGradeData[sub][s.id][p.key] = Math.floor(Math.random() * 30) + 60; }); }); });
        function renderGrades() {
            const subject = document.getElementById('gradeSubject').value; const classF = document.getElementById('gradeClass').value; let filtered = teacherStudents; if (classF !== 'all') filtered = filtered.filter(s => s.class === classF);
            const container = document.getElementById('gradesList'); if (filtered.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-star text-4xl mb-3"></i><p>' + tr('لا يوجد طلاب') + '</p></div>'; return; }
            const data = teacherGradeData[subject] || {};
            container.innerHTML = '<table class="w-full text-right border-collapse min-w-[900px]"><thead><tr class="border-b-2 border-gray-200 bg-gray-50"><th class="p-2 text-gray-600 font-semibold text-sm sticky right-0 bg-gray-50">' + tr('الطالب') + '</th><th class="p-2 text-gray-600 font-semibold text-sm">' + tr('الصف') + '</th>' + gradePeriods.map(p => '<th class="p-2 text-gray-600 font-semibold text-xs text-center" title="' + tr(p.label) + '">' + tr(p.label) + '<br><span class="text-gray-400 font-normal">/' + p.total + '</span></th>').join('') + '<th class="p-2 text-gray-600 font-semibold text-sm"></th></tr></thead><tbody>' + filtered.map(s => { const sd = data[s.id] || {}; return '<tr class="border-b border-gray-100 hover:bg-purple-50 transition-colors"><td class="p-2 sticky right-0 bg-white hover:bg-purple-50"><div class="flex items-center gap-2"><div class="w-7 h-7 rounded-full bg-gradient-to-br from-blue-500 to-blue-700 flex items-center justify-center text-white text-xs font-bold">' + s.avatar + '</div><span class="font-semibold text-gray-800 text-sm">' + s.name + '</span></div></td><td class="p-2 text-gray-500 text-xs">' + s.class + '</td>' + gradePeriods.map(p => { const val = sd[p.key] || 0; return '<td class="p-1 text-center"><input type="number" id="grade-' + subject + '-' + p.key + '-' + s.id + '" value="' + val + '" min="0" max="' + p.total + '" class="w-16 px-2 py-1.5 border border-gray-200 rounded-lg focus:outline-none focus:border-purple-500 text-center text-sm"></td>'; }).join('') + '<td class="p-2 text-center"><button onclick="saveGrade(' + s.id + ', \'' + subject + '\')" class="px-3 py-1.5 bg-purple-500 text-white font-semibold rounded-lg hover:bg-purple-600 transition-all text-xs"><i class="fas fa-save ml-1"></i>' + tr('حفظ') + '</button></td></tr>'; }).join('') + '</tbody></table>';
        }
        function saveGrade(id, subject) { const data = teacherGradeData[subject] || {}; let anyError = false; gradePeriods.forEach(p => { const inp = document.getElementById('grade-' + subject + '-' + p.key + '-' + id); if (inp) { const val = parseInt(inp.value); if (!isNaN(val) && val >= 0 && val <= p.total) { if (!data[id]) data[id] = {}; data[id][p.key] = val; } else { anyError = true; } } }); if (anyError) showToast(tr('بعض القيم غير صحيحة (تأكد من الدرجات)')); else { const s = teacherStudents.find(st => st.id === id); showToast(tr('تم حفظ درجات') + ' ' + s.name + ' في ' + subject); } }
        function renderAttendance() { const subject = document.getElementById('attSubject').value; const classId = document.getElementById('attClass').value; const date = document.getElementById('attDate').value; if (!date) return; const records = getAttendance(subject, classId, date); const classStudents = teacherStudents.filter(s => s.class === classId); const container = document.getElementById('attendanceList'); if (classStudents.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-users text-4xl mb-3"></i><p>' + tr('لا يوجد طلاب') + '</p></div>'; return; } container.innerHTML = '<div class="text-sm text-gray-500 mb-3">' + tr('المادة:') + ' ' + subject + ' | ' + tr('التاريخ:') + ' ' + date + '</div>' + classStudents.map(s => '<div class="flex items-center gap-4 p-3 rounded-xl hover:bg-gray-50 transition-colors"><div class="w-10 h-10 rounded-full bg-gradient-to-br from-blue-500 to-blue-700 flex items-center justify-center text-white text-sm font-bold">' + s.avatar + '</div><div class="flex-1"><p class="font-semibold text-gray-800">' + s.name + '</p></div><button onclick="toggleAtt(' + s.id + ', \'' + subject + '\', \'' + classId + '\', \'' + date + '\')" class="px-5 py-2 rounded-xl font-semibold text-sm transition-all ' + (records[s.id] ? 'bg-green-100 text-green-600' : 'bg-red-100 text-red-600') + '">' + (records[s.id] ? tr('حاضر') : tr('غائب')) + '</button></div>').join(''); }
        function toggleAtt(id, subject, classId, date) { teacherAttendanceData[subject][classId][date][id] = !teacherAttendanceData[subject][classId][date][id]; renderAttendance(); }
        function saveAttendance() { const subject = document.getElementById('attSubject').value; const classId = document.getElementById('attClass').value; const date = document.getElementById('attDate').value; showToast(tr('تم حفظ غياب') + ' ' + subject + ' ' + tr('الصف') + ' ' + classId + ' ' + tr('التاريخ:') + ' ' + date); }
        function toggleUploadFile() { document.getElementById('uploadFileForm').classList.toggle('hidden'); }
        function renderFiles() { const container = document.getElementById('filesList'); if (teacherFilesData.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-folder-open text-4xl mb-3"></i><p>' + tr('لا توجد ملفات') + '</p></div>'; return; } const grouped = {}; teacherFilesData.forEach(f => { const key = f.subject + ' - ' + f.class; if (!grouped[key]) grouped[key] = []; grouped[key].push(f); }); container.innerHTML = Object.entries(grouped).map(([key, files]) => '<div class="mb-4"><h4 class="font-bold text-gray-700 mb-2 flex items-center gap-2"><i class="fas fa-folder text-cyan-500"></i>' + key + '</h4>' + files.map(f => '<div class="flex items-center gap-3 p-3 bg-gray-50 rounded-xl mb-2 hover:bg-gray-100 transition-colors cursor-pointer" onclick="showToast(tr(' + "'" + 'جاري تحميل' + "'" + ') + ' + "'" + ' ' + f.file + '...' + "'" + ')"><i class="fas fa-file-pdf text-red-500"></i><span class="text-sm text-gray-700 font-medium flex-1">' + f.title + '</span><span class="text-xs text-gray-400">' + f.file + '</span><button onclick="event.stopPropagation(); deleteFile(' + f.id + ')" class="text-gray-400 hover:text-red-500 p-1"><i class="fas fa-trash"></i></button></div>').join('') + '</div>').join(''); }
        function uploadFile() { const subject = document.getElementById('fileSubject').value; const cls = document.getElementById('fileClass').value; const title = document.getElementById('fileTitle').value; const fi = document.getElementById('fileUpload'); const fn = fi.files[0] ? fi.files[0].name : 'ملف.pdf'; if (!title.trim()) { showToast(tr('الرجاء إدخال اسم الملف')); return; } teacherFilesData.push({ id: Date.now(), subject, class: cls, title, file: fn }); document.getElementById('fileTitle').value = ''; fi.value = ''; document.getElementById('uploadFileName').textContent = ''; document.getElementById('uploadFileForm').classList.add('hidden'); renderFiles(); showToast(tr('تم رفع الملف بنجاح!')); }
        function deleteFile(id) { teacherFilesData = teacherFilesData.filter(f => f.id !== id); renderFiles(); showToast(tr('تم حذف الملف')); }
        function showTeacherBulkNotifModal() { document.getElementById('teacherBulkNotifModal').classList.add('active'); }
        function closeTeacherBulkNotifModal() { document.getElementById('teacherBulkNotifModal').classList.remove('active'); }
        function sendBulkNotification() { const cls = document.getElementById('bulkNotifClass').value; const title = document.getElementById('bulkNotifTitle').value; const desc = document.getElementById('bulkNotifDesc').value; if (!title.trim() || !desc.trim()) { showToast(tr('الرجاء ملء جميع الحقول')); return; } const label = cls === 'all' ? tr('جميع الصفوف') : tr('الصف') + ' ' + cls; teacherNotifs.unshift({ title, desc: desc + ' (' + label + ')', time: 'الآن', icon: 'fa-bullhorn', color: 'text-yellow-600', bg: 'bg-yellow-100' }); document.getElementById('bulkNotifTitle').value = ''; document.getElementById('bulkNotifDesc').value = ''; closeTeacherBulkNotifModal(); document.getElementById('fullNotifList').innerHTML = teacherNotifs.map(n => '<div class="flex items-start gap-4 p-4 rounded-2xl bg-gray-50 hover:bg-gray-100 transition-colors"><div class="w-10 h-10 rounded-full ' + n.bg + ' flex items-center justify-center shrink-0"><i class="fas ' + n.icon + ' ' + n.color + '"></i></div><div class="flex-1"><p class="text-sm font-semibold text-gray-800">' + n.title + '</p><p class="text-xs text-gray-500">' + n.desc + '</p></div><span class="text-xs text-gray-400">' + n.time + '</span></div>').join(''); showToast(tr('تم إرسال الإشعار إلى') + ' ' + label); }
        function showTeacherSettingsModal() { document.getElementById('teacherSettingsModal').classList.add('active'); }
        function closeTeacherSettingsModal() { document.getElementById('teacherSettingsModal').classList.remove('active'); }
        function changePassword(event) { event.preventDefault(); const newPass = document.getElementById('teacherNewPass') ? document.getElementById('teacherNewPass').value : document.getElementById('newPass').value; const confirm = document.getElementById('teacherConfirmPass') ? document.getElementById('teacherConfirmPass').value : document.getElementById('confirmPass').value; if (newPass !== confirm) { showToast(tr('كلمة المرور الجديدة غير متطابقة')); return; } if (newPass.length < 6) { showToast(tr('كلمة المرور يجب أن تكون 6 أحرف على الأقل')); return; } showToast(tr('تم تغيير كلمة المرور بنجاح!')); }
        function teacherSetTheme(theme) { if (theme === 'dark') { document.body.classList.add('dark-mode'); document.getElementById('teacherThemeLight').classList.remove('border-blue-500'); document.getElementById('teacherThemeDark').classList.add('border-blue-500'); showToast(tr('تم تطبيق الثيم الداكن')); } else { document.body.classList.remove('dark-mode'); document.getElementById('teacherThemeDark').classList.remove('border-blue-500'); document.getElementById('teacherThemeLight').classList.add('border-blue-500'); showToast(tr('تم تطبيق الثيم الفاتح')); } }
        function teacherSetLanguage(lang) { currentLang = lang; if (lang === 'en') { document.documentElement.lang = 'en'; document.documentElement.dir = 'ltr'; document.getElementById('teacherLangAr').classList.remove('border-green-500'); document.getElementById('teacherLangEn').classList.add('border-green-500'); document.title = 'Smart Education Lighthouse - Teacher'; applyTeacherTranslation('en'); showToast('Language changed to English'); } else { document.documentElement.lang = 'ar'; document.documentElement.dir = 'rtl'; document.getElementById('teacherLangEn').classList.remove('border-green-500'); document.getElementById('teacherLangAr').classList.add('border-green-500'); document.title = 'منارة التعليم الذكي - الأستاذ'; applyTeacherTranslation('ar'); showToast('تم تغيير اللغة إلى العربية'); } const page = document.querySelector('.page-content:not(.hidden)'); if (page) { const id = page.id.replace('page-', ''); if (typeof window['render' + id.charAt(0).toUpperCase() + id.slice(1)] === 'function') { window['render' + id.charAt(0).toUpperCase() + id.slice(1)](); } } renderTodaySchedule(); renderRecentAssignments(); renderWeekTable(); if (document.getElementById('teacherNotifModal') && document.getElementById('teacherNotifModal').classList.contains('active')) showTeacherNotifModal(); }
        function applyTeacherTranslation(lang) { document.querySelectorAll('[data-i18n]').forEach(el => { const key = el.getAttribute('data-i18n'); if (lang === 'ar') el.textContent = key; else if (trEn[key]) el.textContent = trEn[key]; }); document.querySelectorAll('[data-i18n-placeholder]').forEach(el => { const key = el.getAttribute('data-i18n-placeholder'); el.placeholder = lang === 'ar' ? key : (trEn[key] || key); }); document.querySelectorAll('[data-i18n-option]').forEach(el => { const key = el.getAttribute('data-i18n-option'); if (lang === 'ar') el.textContent = key; else if (trEn[key]) el.textContent = trEn[key]; }); }

        // ===== Student JavaScript =====
        const studentSubjects = [
            { name: 'الرياضيات', color: '#3b82f6', teacher: 'أحمد سعيد', grade: '95', gradeColor: '#3b82f6' },
            { name: 'العلوم', color: '#10b981', teacher: 'خالد عمر', grade: '88', gradeColor: '#10b981' },
            { name: 'العربية', color: '#f59e0b', teacher: 'منى أحمد', grade: '92', gradeColor: '#f59e0b' },
            { name: 'الإنجليزية', color: '#8b5cf6', teacher: 'سارة جون', grade: '85', gradeColor: '#8b5cf6' },
            { name: 'التاريخ', color: '#ec4899', teacher: 'علي محمد', grade: '90', gradeColor: '#ec4899' },
            { name: 'الجغرافيا', color: '#06b6d4', teacher: 'فاطمة علي', grade: '87', gradeColor: '#06b6d4' }
        ];
        const studentWeekScheduleData = {
            0: [ { time: '8:00 - 8:45', subject: 'الرياضيات' }, { time: '9:00 - 9:45', subject: 'العلوم' }, { time: '10:00 - 10:45', subject: 'العربية' }, { time: '11:00 - 11:45', subject: 'الإنجليزية' } ],
            1: [ { time: '8:00 - 8:45', subject: 'العربية' }, { time: '9:00 - 9:45', subject: 'الإنجليزية' }, { time: '10:00 - 10:45', subject: 'الرياضيات' }, { time: '11:00 - 11:45', subject: 'التاريخ' } ],
            2: [ { time: '8:00 - 8:45', subject: 'التاريخ' }, { time: '9:00 - 9:45', subject: 'الجغرافيا' }, { time: '10:00 - 10:45', subject: 'العلوم' }, { time: '11:00 - 11:45', subject: 'الرياضيات' } ],
            3: [ { time: '8:00 - 8:45', subject: 'الرياضيات' }, { time: '9:00 - 9:45', subject: 'العربية' }, { time: '10:00 - 10:45', subject: 'الإنجليزية' }, { time: '11:00 - 11:45', subject: 'الجغرافيا' } ],
            4: [ { time: '8:00 - 8:45', subject: 'الإنجليزية' }, { time: '9:00 - 9:45', subject: 'العلوم' }, { time: '10:00 - 10:45', subject: 'العربية' }, { time: '11:00 - 11:45', subject: 'الرياضيات' } ]
        };
        const studentSubjectFiles = [
            { name: 'الرياضيات', files: ['تمارين الفصل الرابع.pdf', 'شرح النظريات.pdf', 'حلول تمارين.pdf'] },
            { name: 'العلوم', files: ['مشروع الطاقة.pdf', 'تجارب مختبرية.pdf'] }, { name: 'العربية', files: ['نص الإعراب.pdf', 'قواعد النحو.pdf', 'قطع فهم مقروء.pdf'] },
            { name: 'الإنجليزية', files: ['Unit 5 Grammar.pdf', 'Vocabulary List.pdf'] }, { name: 'التاريخ', files: ['ملخص العصر العباسي.pdf'] },
            { name: 'الجغرافيا', files: ['خرائط العالم.pdf', 'المناخ والتضاريس.pdf'] }
        ];
        let studentCurrentDayIndex = new Date().getDay();
        let studentTodos = [
            { id: 1, title: 'حل تمارين الرياضيات ص 45-46', type: 'homework', date: 'اليوم', important: true },
            { id: 2, title: 'اختبار العلوم يوم الأحد', type: 'exam', date: '18 مايو', important: true },
            { id: 3, title: 'مشروع الجغرافيا', type: 'project', date: '20 مايو', important: false },
            { id: 4, title: 'قراءة قصة العربية', type: 'homework', date: 'اليوم', important: false },
            { id: 5, title: 'مراجعة الإنجليزية', type: 'exam', date: '19 مايو', important: true }
        ];
        const studentNotifs = [
            { title: 'موعد اختبار الرياضيات', desc: 'الأحد القادم', time: 'منذ ساعة', icon: 'fa-exclamation-circle', color: 'text-yellow-600', bg: 'bg-yellow-100' },
            { title: 'واجب العلوم جاهز', desc: 'أسرع التسليم', time: 'منذ ساعتين', icon: 'fa-file-alt', color: 'text-blue-600', bg: 'bg-blue-100' },
            { title: 'اجتماع أولياء الأمور', desc: 'غداً الساعة 10 صباحاً', time: 'منذ 3 ساعات', icon: 'fa-users', color: 'text-green-600', bg: 'bg-green-100' }
        ];
        const studentWeekSchedule = [
            { period: '1', subjects: ['الرياضيات', 'العربية', 'التاريخ', 'الرياضيات', 'الإنجليزية'] },
            { period: '2', subjects: ['العلوم', 'الإنجليزية', 'الجغرافيا', 'العلوم', 'العربية'] },
            { period: '3', subjects: ['العربية', 'الرياضيات', 'العلوم', 'التاريخ', 'الرياضيات'] },
            { period: '4', subjects: ['الإنجليزية', 'العلوم', 'الرياضيات', 'العربية', 'العلوم'] },
            { period: '5', subjects: ['التاريخ', 'الجغرافيا', 'الإنجليزية', 'الجغرافيا', '-'] }
        ];
        const now = new Date();
        const dateEl = document.getElementById('currentDate');
        if (dateEl) dateEl.textContent = now.toLocaleDateString('ar-SA', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' });

        function studentRenderSubjects() {
            const grid = document.getElementById('subjectsGrid'); if (!grid) return;
            grid.innerHTML = studentSubjects.map(s => '<div class="subject-card" onclick="showStudentSubjectModal(' + "'" + s.name + "'" + ')" style="--card-color: ' + s.color + '"><div class="flex items-center justify-between mb-4"><div class="w-14 h-14 rounded-2xl flex items-center justify-center" style="background: ' + s.color + '20"><i class="fas fa-book text-xl" style="color: ' + s.color + '"></i></div></div><h4 class="font-bold text-gray-800 text-lg mb-1">' + s.name + '</h4><p class="text-sm text-gray-500">' + s.teacher + '</p></div>').join('');
        }
        function studentChangeScheduleDay(direction) { studentCurrentDayIndex += direction; if (studentCurrentDayIndex > 6) studentCurrentDayIndex = 0; if (studentCurrentDayIndex < 0) studentCurrentDayIndex = 6; studentRenderSubjects(); studentRenderTodaySchedule(); }
        function studentRenderTodaySchedule() {
            const container = document.getElementById('todaySchedule'); if (!container) return;
            const dayIndex = studentCurrentDayIndex; const dayName = dayNames[dayIndex]; const todayNameEl = document.getElementById('todayName'); const todayDateEl = document.getElementById('todayDate');
            if (todayNameEl) todayNameEl.textContent = dayName; if (todayDateEl) todayDateEl.textContent = now.toLocaleDateString('ar-SA', { day: 'numeric', month: 'long', year: 'numeric' });
            if (dayIndex === 5 || dayIndex === 6) { container.innerHTML = '<div class="text-center py-12"><div class="w-20 h-20 rounded-full bg-red-100 flex items-center justify-center mx-auto mb-4"><i class="fas fa-coffee text-red-500 text-4xl"></i></div><h3 class="text-2xl font-bold text-gray-800 mb-2">يوم العطلة</h3><p class="text-gray-500">' + dayName + ' - استمتع بعطلة نهاية الأسبوع!</p></div>'; return; }
            const daySchedule = studentWeekScheduleData[dayIndex] || [];
            container.innerHTML = daySchedule.map(item => '<div class="schedule-item"><span class="time-badge">' + item.time + '</span><div class="flex-1"><p class="font-semibold text-gray-800">' + item.subject + '</p></div></div>').join('');
        }
        function studentRenderTodos(filter = 'all') {
            const container = document.getElementById('todoList'); if (!container) return;
            let filteredTodos = filter === 'all' ? studentTodos : studentTodos.filter(t => t.type === filter);
            if (filteredTodos.length === 0) { container.innerHTML = '<div class="text-center py-8 text-gray-500"><i class="fas fa-clipboard-list text-4xl mb-3"></i><p>لا توجد مهام</p></div>'; return; }
            container.innerHTML = filteredTodos.map(todo => '<div class="todo-item"><div class="todo-checkbox" onclick="studentToggleTodo(' + todo.id + ', this)"><i class="fas fa-check text-white text-sm hidden"></i></div><div class="flex-1"><p class="font-semibold text-gray-800 text-base ' + (todo.important ? 'text-red-600' : '') + '">' + todo.title + '</p><p class="text-sm text-gray-500">' + (todo.deadline ? '📅 ' + todo.deadline : todo.date) + '</p></div><span class="px-4 py-1.5 rounded-full text-xs font-semibold ' + (todo.type === 'homework' ? 'bg-blue-100 text-blue-600' : todo.type === 'exam' ? 'bg-red-100 text-red-600' : todo.type === 'project' ? 'bg-purple-100 text-purple-600' : 'bg-gray-100 text-gray-600') + '">' + (todo.type === 'homework' ? 'واجب' : todo.type === 'exam' ? 'اختبار' : todo.type === 'project' ? 'مشروع' : 'أخرى') + '</span><button onclick="studentDeleteTask(' + todo.id + ', event)" class="text-gray-400 hover:text-red-500 p-2 mr-2"><i class="fas fa-trash"></i></button></div>').join('');
        }
        function studentFilterTodos(filter, btn) { document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active')); btn.classList.add('active'); studentRenderTodos(filter); }
        function studentRenderNotifications() {
            const container = document.getElementById('notificationsList'); if (!container) return;
            container.innerHTML = studentNotifs.map(n => '<div class="flex items-start gap-4 p-4 bg-gray-50 rounded-2xl hover:bg-gray-100 transition-colors cursor-pointer"><div class="w-12 h-12 rounded-xl ' + n.bg + ' flex items-center justify-center shadow"><i class="fas ' + n.icon + ' ' + n.color + ' text-lg"></i></div><div class="flex-1"><p class="font-semibold text-gray-800">' + n.title + '</p><p class="text-sm text-gray-500">' + n.desc + '</p></div><span class="text-xs text-gray-400">' + n.time + '</span></div>').join('');
        }
        function studentRenderWeekTable() {
            const tb = document.getElementById('weekTableBody'); if (!tb) return;
            tb.innerHTML = studentWeekSchedule.map(row => '<tr class="border-b border-gray-100"><td class="p-3 font-bold text-gray-600 text-sm">' + row.period + '</td>' + row.subjects.map(sub => '<td class="p-3 text-sm">' + (sub !== '-' ? '<span class="bg-blue-100 text-blue-700 px-3 py-1.5 rounded-full text-xs font-semibold">' + sub + '</span>' : '<span class="text-gray-300">-</span>') + '</td>').join('') + '</tr>').join('');
        }
        function studentToggleTaskForm() { const form = document.getElementById('addTaskForm'); if (!form) return; form.classList.toggle('hidden'); if (!form.classList.contains('hidden')) document.getElementById('newTaskTitle').focus(); }
        function studentAddTask(event) { event.preventDefault(); const title = document.getElementById('newTaskTitle').value; const type = document.getElementById('newTaskType').value; const daySelect = document.getElementById('newTaskDay'); const selectedDay = daySelect.value || 'اليوم'; if (title.trim()) { studentTodos.unshift({ id: Date.now(), title, type, date: selectedDay, important: false, deadline: selectedDay }); document.getElementById('newTaskTitle').value = ''; daySelect.value = ''; document.getElementById('newTaskType').value = 'homework'; studentRenderTodos(); showToast('تمت إضافة المهمة بنجاح!'); } }
        function studentDeleteTask(id, event) { event.stopPropagation(); studentTodos = studentTodos.filter(t => t.id !== id); studentRenderTodos(); showToast('تم حذف المهمة'); }
        function studentToggleTodo(id, element) { element.classList.toggle('checked'); element.querySelector('i').classList.toggle('hidden'); }
        function showStudentProfileModal() { document.getElementById('studentProfileModal').classList.add('active'); }
        function closeStudentProfileModal() { document.getElementById('studentProfileModal').classList.remove('active'); }
        function showStudentHomeworkModal() { document.getElementById('studentHomeworkModal').classList.add('active'); document.getElementById('hwFile').value = ''; document.getElementById('hwNote').value = ''; document.getElementById('hwFileName').textContent = ''; studentRenderSubmittedHW(); }
        function closeStudentHomeworkModal() { document.getElementById('studentHomeworkModal').classList.remove('active'); }
        let studentSubmittedHW = [
            { subject: 'الرياضيات', file: 'تمارين_ص45.pdf', note: 'تم الحل كاملاً', date: '15 مايو' },
            { subject: 'العلوم', file: 'مشروع_الطاقة.docx', note: '', date: '12 مايو' },
        ];
        function studentRenderSubmittedHW() {
            const container = document.getElementById('submittedHomeworks');
            if (studentSubmittedHW.length === 0) { container.innerHTML = '<div class="text-center py-6 text-gray-400"><i class="fas fa-inbox text-3xl mb-2"></i><p class="text-sm">لا يوجد واجبات مسلمة بعد</p></div>'; return; }
            container.innerHTML = studentSubmittedHW.map(h => '<div class="flex items-center gap-3 bg-green-50 rounded-xl px-4 py-3"><i class="fas fa-check-circle text-green-500"></i><div class="flex-1"><p class="text-sm font-semibold text-gray-800">' + h.subject + '</p><p class="text-xs text-gray-500">' + h.file + (h.note ? ' - ' + h.note : '') + '</p></div><span class="text-xs text-gray-400">' + h.date + '</span></div>').join('');
        }
        function studentSubmitHomework() { const subject = document.getElementById('hwSubject').value; const fileInput = document.getElementById('hwFile'); const fileName = fileInput.files[0] ? fileInput.files[0].name : 'بدون ملف'; const note = document.getElementById('hwNote').value.trim(); if (!fileInput.files[0]) { showToast('الرجاء اختيار ملف لرفعه'); return; } const today = new Date().toLocaleDateString('ar-SA', { day: 'numeric', month: 'long' }); studentSubmittedHW.unshift({ subject, file: fileName, note, date: today }); studentRenderSubmittedHW(); document.getElementById('hwFile').value = ''; document.getElementById('hwNote').value = ''; document.getElementById('hwFileName').textContent = ''; showToast('تم رفع الواجب لمادة ' + subject + ' بنجاح!'); }
        function showStudentSubjectModal(subjectName) {
            const subject = studentSubjects.find(s => s.name === subjectName);
            if (subject) {
                document.getElementById('modalSubjectName').textContent = subject.name;
                document.getElementById('modalTeacherName').textContent = subject.teacher;
                document.getElementById('modalHomeworks').innerHTML = '<div class="bg-yellow-50 rounded-xl p-3"><p class="font-semibold text-gray-800">حل تمارين صفحة 45</p><p class="text-sm text-gray-500">موعد التسليم: الأحد</p></div><div class="bg-blue-50 rounded-xl p-3 mt-2"><p class="font-semibold text-gray-800">فصل جديد - اختبار</p><p class="text-sm text-gray-500">تاريخ الامتحان: 25 مايو</p></div>';
                const files = studentSubjectFiles.find(f => f.name === subject.name);
                const fc = document.getElementById('subjectFiles');
                if (files && files.files.length > 0) { fc.innerHTML = files.files.map(f => '<div class="flex items-center gap-3 bg-gray-50 rounded-xl px-4 py-3 hover:bg-gray-100 transition-colors cursor-pointer" onclick="showToast(' + "'" + 'جاري تحميل ' + "'" + ' + ' + "'" + f + "'" + ')"><i class="fas fa-file-pdf text-red-500"></i><span class="text-sm text-gray-700 font-medium">' + f + '</span></div>').join(''); }
                else { fc.innerHTML = '<div class="text-center py-4 text-gray-400"><i class="fas fa-folder-open text-2xl mb-2"></i><p class="text-sm">لا توجد ملفات بعد</p></div>'; }
                document.getElementById('studentSubjectModal').classList.add('active');
                studentLoadSubjectConversation(subject.teacher);
            }
        }
        let studentMessages = [
            { id: 1, teacher: 'أحمد سعيد', text: 'مرحباً أحمد، لدي سؤال حول التمرين في الصفحة 45', file: '', time: '10:30 ص', direction: 'sent' },
            { id: 2, teacher: 'أحمد سعيد', text: 'وعليكم السلام. التمرين يحتاج تطبيق قانون فيثاغورس، جرب تحله مرة ثانية', file: '', time: '10:35 ص', direction: 'received' },
            { id: 3, teacher: 'خالد عمر', text: 'استاذ، متى موعد تسليم مشروع العلوم؟', file: '', time: 'الأمس', direction: 'sent' },
            { id: 4, teacher: 'خالد عمر', text: 'موعد التسليم يوم الأحد القادم إن شاء الله', file: '', time: 'الأمس', direction: 'received' },
            { id: 5, teacher: 'أحمد سعيد', text: 'شكراً جزيلاً استاذ', file: '', time: '10:40 ص', direction: 'sent' },
        ];
        function studentLoadSubjectConversation(teacher) {
            const container = document.getElementById('subjectConversation'); if (!container) return;
            const msgs = studentMessages.filter(m => m.teacher === teacher);
            if (msgs.length === 0) { container.innerHTML = '<div class="text-center py-6 text-gray-500"><i class="fas fa-comment-dots text-3xl mb-2"></i><p class="text-sm">لا توجد رسائل سابقة مع هذا الاستاذ</p></div>'; return; }
            container.innerHTML = msgs.map(m => '<div class="flex ' + (m.direction === 'sent' ? 'justify-start' : 'justify-end') + '"><div class="msg-bubble ' + (m.direction === 'sent' ? 'msg-sent' : 'msg-received') + '"><p class="text-sm">' + m.text + '</p>' + (m.file ? '<p class="text-xs mt-1 opacity-70"><i class="fas fa-paperclip ml-1"></i>' + m.file + '</p>' : '') + '<p class="text-xs mt-1 ' + (m.direction === 'sent' ? 'text-blue-200' : 'text-gray-400') + '">' + m.time + '</p></div></div>').join('');
        }
        function studentSendSubjectMessage(event) { event.preventDefault(); const teacher = document.getElementById('modalTeacherName').textContent; const text = document.getElementById('subjectMsgText').value; const fi = document.getElementById('subjectMsgFile'); const fn = fi.files[0] ? fi.files[0].name : ''; if (!text.trim()) { showToast('الرجاء كتابة رسالة'); return; } studentMessages.push({ id: Date.now(), teacher, text, file: fn, time: new Date().toLocaleTimeString('ar-SA', { hour: '2-digit', minute: '2-digit' }), direction: 'sent' }); document.getElementById('subjectMsgText').value = ''; fi.value = ''; document.getElementById('subjectMsgFileName').textContent = ''; studentLoadSubjectConversation(teacher); showToast('تم إرسال رسالتك إلى ' + teacher + ' بنجاح!'); }
        function closeStudentSubjectModal() { document.getElementById('studentSubjectModal').classList.remove('active'); }
        function showStudentWeekModal() { document.getElementById('studentWeekModal').classList.add('active'); }
        function closeStudentWeekModal() { document.getElementById('studentWeekModal').classList.remove('active'); }
        function showStudentNotifModal() {
            document.getElementById('studentNotifModal').classList.add('active'); const container = document.getElementById('fullNotifList');
            container.innerHTML = studentNotifs.map(n => '<div class="flex items-start gap-4 p-4 rounded-2xl bg-gray-50 hover:bg-gray-100 transition-colors"><div class="w-10 h-10 rounded-full ' + (n.icon === 'home' ? 'bg-blue-100' : n.icon === 'book' ? 'bg-green-100' : n.icon === 'edit' ? 'bg-purple-100' : n.icon === 'star' ? 'bg-yellow-100' : 'bg-orange-100') + ' flex items-center justify-center shrink-0"><i class="fas fa-' + (n.icon === 'home' ? 'home' : n.icon === 'book' ? 'book' : n.icon === 'edit' ? 'pen' : n.icon === 'star' ? 'star' : 'bell') + ' ' + (n.icon === 'home' ? 'text-blue-600' : n.icon === 'book' ? 'text-green-600' : n.icon === 'edit' ? 'text-purple-600' : n.icon === 'star' ? 'text-yellow-600' : 'text-orange-600') + '"></i></div><div class="flex-1"><p class="text-sm font-semibold text-gray-800">' + n.text + '</p><p class="text-xs text-gray-400 mt-1">' + n.time + '</p></div>' + (n.badge ? '<span class="px-3 py-1 text-xs font-bold rounded-full ' + (n.badge === 'جديد' ? 'bg-red-100 text-red-600' : 'bg-gray-100 text-gray-500') + ' shrink-0">' + n.badge + '</span>' : '') + '</div>').join('');
        }
        function closeStudentNotifModal() { document.getElementById('studentNotifModal').classList.remove('active'); }
        function showStudentSettingsModal() { document.getElementById('studentSettingsModal').classList.add('active'); }
        function closeStudentSettingsModal() { document.getElementById('studentSettingsModal').classList.remove('active'); }
        function studentSetTheme(theme) {
            if (theme === 'dark') {
                document.body.classList.add('dark-mode');
                document.getElementById('studentThemeLight').classList.remove('border-blue-500');
                document.getElementById('studentThemeDark').classList.add('border-blue-500');
                showToast('تم تطبيق الثيم الداكن');
            } else {
                document.body.classList.remove('dark-mode');
                document.getElementById('studentThemeDark').classList.remove('border-blue-500');
                document.getElementById('studentThemeLight').classList.add('border-blue-500');
                showToast('تم تطبيق الثيم الفاتح');
            }
        }
        function studentSetLanguage(lang) {
            if (lang === 'en') {
                document.documentElement.lang = 'en'; document.documentElement.dir = 'ltr';
                document.getElementById('studentLangAr').classList.remove('border-green-500');
                document.getElementById('studentLangEn').classList.add('border-green-500');
                document.title = 'Smart Education Lighthouse - Student'; applyStudentTranslation('en'); showToast('Language changed to English');
            } else {
                document.documentElement.lang = 'ar'; document.documentElement.dir = 'rtl';
                document.getElementById('studentLangEn').classList.remove('border-green-500');
                document.getElementById('studentLangAr').classList.add('border-green-500');
                document.title = 'منارة التعليم الذكي - الطالب'; applyStudentTranslation('ar'); showToast('تم تغيير اللغة إلى العربية');
            }
        }
        function applyStudentTranslation(lang) {
            const en = { 'الرئيسية': 'Home', 'المواد': 'Subjects', 'الجدول': 'Schedule', 'الواجبات': 'Homework', 'مراسلة الاستاذ': 'Contact Teacher', 'الإشعارات': 'Notifications', 'الإعدادات': 'Settings', 'تسجيل خروج': 'Logout', 'الصفوف المدرسية': 'School Classes', 'جدول اليوم': 'Today\'s Schedule', 'المهام اليومية': 'Daily Tasks', 'إضافة': 'Add', 'الكل': 'All', 'واجبات': 'Homework', 'اختبارات': 'Exams', 'مشاريع': 'Projects', 'أخرى': 'Other', 'إغلاق': 'Close', 'إرسال': 'Send', 'رفع': 'Upload', 'القائمة': 'Menu', 'الاستاذ': 'Teacher', 'الرسالة': 'Message', 'تحديث كلمة المرور': 'Update Password', 'الثيم': 'Theme', 'فاتح': 'Light', 'داكن': 'Dark', 'اللغة': 'Language', 'تغيير كلمة المرور': 'Change Password', 'الغيابات': 'Absences', 'كلمة المرور الحالية': 'Current Password', 'كلمة المرور الجديدة': 'New Password', 'تأكيد كلمة المرور': 'Confirm Password', 'أضف مهمة جديدة...': 'Add a new task...', 'الجدول الأسبوعي': 'Weekly Schedule', 'إضافة مهمة': 'Add Task', 'التلفزيون التربوي': 'Educational TV' };
            document.querySelectorAll('[data-i18n]').forEach(el => { const key = el.getAttribute('data-i18n'); if (lang === 'ar') { el.textContent = key; } else if (en[key]) { el.textContent = en[key]; } });
            document.querySelectorAll('[data-i18n-placeholder]').forEach(el => { const key = el.getAttribute('data-i18n-placeholder'); if (lang === 'ar') { el.placeholder = key; } else if (en[key]) { el.placeholder = en[key]; } });
        }

        // DOM Ready Events
        document.addEventListener('DOMContentLoaded', function() {
            const msgFile = document.getElementById('subjectMsgFile');
            if (msgFile) { msgFile.addEventListener('change', function() { document.getElementById('subjectMsgFileName').textContent = this.files[0] ? this.files[0].name : ''; }); }
            const hwFile = document.getElementById('hwFile');
            if (hwFile) { hwFile.addEventListener('change', function() { document.getElementById('hwFileName').textContent = this.files[0] ? this.files[0].name : ''; }); }
        });

        // ===== تهيئة الصفحات والمودالات =====
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') { document.querySelectorAll('.modal-overlay.active').forEach(m => m.classList.remove('active')); }
        });
        document.querySelectorAll('.modal-overlay').forEach(m => {
            m.addEventListener('click', function(e) { if (e.target === this) this.classList.remove('active'); });
        });
    </script>
</body>
</html>
"@

[System.IO.File]::WriteAllText("C:\ayman\ayman.html", $mergedHtml, [System.Text.Encoding]::UTF8)
Write-Host "Merge complete! Output written to C:\ayman\ayman.html"
$len = (Get-Content "C:\ayman\ayman.html" | Measure-Object -Line).Lines
Write-Host "Total lines: $len"
