# Merge script: read 3 HTML files, build merged output

$src = @{}
$src.ayman = [System.IO.File]::ReadAllText("C:\ayman\ayman.html")
$src.teacher = [System.IO.File]::ReadAllText("C:\ayman\teacher.html")
$src.student = [System.IO.File]::ReadAllText("C:\ayman\student.html")

function Extract-CSS($html) {
    $m = [regex]::Match($html, '<style>(.*?)</style>', 'Singleline')
    return $m.Groups[1].Value
}

function Extract-HTML($html, [regex]$pattern) {
    $m = $pattern.Match($html)
    if ($m.Success) { return $m.Groups[1].Value }
    return ''
}

# Extract CSS from all three
$css = @(
    "/* === from ayman.html === */",
    (Extract-CSS $src.ayman),
    "",
    "/* === from teacher.html === */",
    ((Extract-CSS $src.teacher) -replace '\.assign-modal', '.teacher-assign-modal' -replace '\.msg-modal', '.teacher-msg-modal' -replace '\.notif-modal', '.teacher-notif-modal' -replace '\.week-modal', '.teacher-week-modal' -replace '\.settings-modal', '.teacher-settings-modal' -replace '\.bulknotif-modal', '.teacher-bulknotif-modal'),
    "",
    "/* === from student.html === */",
    ((Extract-CSS $src.student) -replace '\.profile-modal', '.student-profile-modal' -replace '\.subject-modal', '.student-subject-modal' -replace '\.week-modal', '.student-week-modal' -replace '\.settings-modal', '.student-settings-modal' -replace '\.notif-modal', '.student-notif-modal' -replace '\.homework-modal', '.student-homework-modal')
)

# Extract head/body wrapper from ayman.html
$headMatch = [regex]::Match($src.ayman, '(<!DOCTYPE html>.*?</head>)', 'Singleline')
$head = $headMatch.Groups[1].Value -replace '<style>.*?</style>', ''

$bgMatch = [regex]::Match($src.ayman, '(<!-- خلفية متحركة -->.*?)(?=<!-- ===== صفحة تسجيل الدخول)', 'Singleline')
$bg = $bgMatch.Groups[1].Value

# Login section
$login = Extract-HTML $src.ayman ([regex]'(<!-- ===== صفحة تسجيل الدخول ===== -->.*?)(?=<!-- ===== واجهة المدير)')

# Admin section  
$admin = Extract-HTML $src.ayman ([regex]'(<!-- ===== واجهة المدير ===== -->.*?)(?=<!-- مودال: إضافة/تعديل مدرس)')

# Admin modals
$adminModals = Extract-HTML $src.ayman ([regex]'(<!-- مودال: إضافة/تعديل مدرس -->.*?)(?=<script>)')

# Teacher HTML (body content)
$teacherBodyHtml = Extract-HTML $src.teacher ([regex]'<body[^>]*>\s*(.*?)(?=<div class="(?:week|assign|msg|notif|settings|bulknotif)-modal)')
if (-not $teacherBodyHtml) {
    $teacherBodyHtml = Extract-HTML $src.teacher ([regex]'<body[^>]*>\s*(.*?)(?=<!-- نافذة الجدول الأسبوعي)')
}

# Transform teacher body onclick handlers
$replaces = @{
    'onclick="showSettingsModal()"' = 'onclick="showTeacherSettingsModal()"'
    'onclick="showWeekModal()"' = 'onclick="showTeacherWeekModal()"'
    'onclick="showNotificationsModal()"' = 'onclick="showTeacherNotifModal()"'
    'onclick="showBulkNotifModal()"' = 'onclick="showTeacherBulkNotifModal()"'
}
foreach ($k in $replaces.Keys) { $teacherBodyHtml = $teacherBodyHtml -replace [regex]::Escape($k), $replaces[$k] }
$teacherBodyHtml = $teacherBodyHtml -replace 'href="ayman\.html"', 'href="#" onclick="logout()"'

# Extract teacher modals
$tModalsList = @()
$tModals = @(
    @{p='week-modal'; pattern='(<!-- نافذة الجدول الأسبوعي -->.*?)(?=<!-- نافذة الإشعارات -->)'; idFrom='weekModal'; idTo='teacherWeekModal'},
    @{p='notif-modal'; pattern='(<!-- نافذة الإشعارات -->.*?)(?=<!-- نافذة إشعار جماعي -->)'; idFrom='notifModal'; idTo='teacherNotifModal'},
    @{p='bulknotif-modal'; pattern='(<!-- نافذة إشعار جماعي -->.*?)(?=<!-- نافذة الإعدادات -->)'; idFrom='bulkNotifModal'; idTo='teacherBulkNotifModal'},
    @{p='settings-modal'; pattern='(<!-- نافذة الإعدادات -->.*?)(?=<script>)'; idFrom='settingsModal'; idTo='teacherSettingsModal'}
)
$tClassMap = @{
    'week-modal'='teacher-week-modal'; 'notif-modal'='teacher-notif-modal'
    'bulknotif-modal'='teacher-bulknotif-modal'; 'settings-modal'='teacher-settings-modal'
}
$tFuncMap = @{
    'closeWeekModal()'='closeTeacherWeekModal()'; 'closeNotificationsModal()'='closeTeacherNotifModal()'
    'closeBulkNotifModal()'='closeTeacherBulkNotifModal()'; 'closeSettingsModal()'='closeTeacherSettingsModal()'
    'showBulkNotifModal()'='showTeacherBulkNotifModal()'
}
foreach ($tm in $tModals) {
    $h = Extract-HTML $src.teacher ([regex]$tm.pattern)
    if ($h) {
        $h = $h -replace "id=`"$($tm.idFrom)`"", "id=`"$($tm.idTo)`""
        foreach ($kc in $tClassMap.Keys) { $h = $h -replace "class=`"$kc`"", "class=`"$($tClassMap[$kc])`"" }
        foreach ($kf in $tFuncMap.Keys) { $h = $h -replace [regex]::Escape($kf), $tFuncMap[$kf] }
        $h = $h -replace 'changePassword\(event\)', 'changePassword(event)'
        $h = $h -replace 'onclick="setTheme', 'onclick="teacherSetTheme'
        $h = $h -replace 'onclick="setLanguage', 'onclick="teacherSetLanguage'
        $h = $h -replace 'id="themeLight"', 'id="teacherThemeLight"'
        $h = $h -replace 'id="themeDark"', 'id="teacherThemeDark"'
        $h = $h -replace 'id="langAr"', 'id="teacherLangAr"'
        $h = $h -replace 'id="langEn"', 'id="teacherLangEn"'
        $h = $h -replace 'id="currentPass"', 'id="teacherCurrentPass"'
        $h = $h -replace 'id="newPass"', 'id="teacherNewPass"'
        $h = $h -replace 'id="confirmPass"', 'id="teacherConfirmPass"'
        $tModalsList += $h
    }
}

# Student HTML (body content)
$studentBodyHtml = Extract-HTML $src.student ([regex]'<body[^>]*>\s*(.*?)(?=<div class="(?:profile|subject|week|notif|homework|settings)-modal)')
if (-not $studentBodyHtml) {
    $studentBodyHtml = Extract-HTML $src.student ([regex]'<body[^>]*>\s*(.*?)(?=<div class="profile-modal)')
}
$studentBodyHtml = $studentBodyHtml -replace 'onclick="showProfileModal\(\)"', 'onclick="showStudentProfileModal()"'
$studentBodyHtml = $studentBodyHtml -replace 'onclick="showWeekModal\(\)"', 'onclick="showStudentWeekModal()"'
$studentBodyHtml = $studentBodyHtml -replace 'onclick="showHomeworkModal\(\)"', 'onclick="showStudentHomeworkModal()"'
$studentBodyHtml = $studentBodyHtml -replace 'onclick="showNotificationsModal\(\)"', 'onclick="showStudentNotifModal()"'
$studentBodyHtml = $studentBodyHtml -replace 'onclick="showSettingsModal\(\)"', 'onclick="showStudentSettingsModal()"'
$studentBodyHtml = $studentBodyHtml -replace 'onclick="showSubjectModal\(', 'onclick="showStudentSubjectModal('
$studentBodyHtml = $studentBodyHtml -replace 'href="ayman\.html"', 'href="#" onclick="logout()"'
$studentBodyHtml = $studentBodyHtml -replace 'onclick="changeScheduleDay\(', 'onclick="studentChangeScheduleDay('
$studentBodyHtml = $studentBodyHtml -replace 'onclick="filterTodos\(', 'onclick="studentFilterTodos('
$studentBodyHtml = $studentBodyHtml -replace 'onclick="toggleTaskForm\(\)"', 'onclick="studentToggleTaskForm()"'
$studentBodyHtml = $studentBodyHtml -replace 'onclick="deleteTask\(', 'onclick="studentDeleteTask('
$studentBodyHtml = $studentBodyHtml -replace 'onclick="toggleTodo\(', 'onclick="studentToggleTodo('
$studentBodyHtml = $studentBodyHtml -replace 'onsubmit="addTask\(event\)"', 'onsubmit="studentAddTask(event)"'

# Student modals
$sModalsList = @()
$sModals = @(
    @{idFrom='profileModal'; idTo='studentProfileModal'; pattern='(<div class="profile-modal".*?)(?=<div class="subject-modal)'},
    @{idFrom='subjectModal'; idTo='studentSubjectModal'; pattern='(<div class="subject-modal".*?)(?=<div class="week-modal)'},
    @{idFrom='weekModal'; idTo='studentWeekModal'; pattern='(<div class="week-modal".*?)(?=<!-- (?:نافذة مراسلة الاستاذ|نافذة الإشعارات كاملة))'},
    @{idFrom='notifModal'; idTo='studentNotifModal'; pattern='(<div class="notif-modal".*?)(?=<!-- نافذة رفع الواجبات)'},
    @{idFrom='homeworkModal'; idTo='studentHomeworkModal'; pattern='(<div class="homework-modal".*?)(?=<!-- نافذة الإعدادات)'},
    @{idFrom='settingsModal'; idTo='studentSettingsModal'; pattern='(<div class="settings-modal".*?)(?=<script>)'}
)
$sClassMap = @{
    'profile-modal'='student-profile-modal'; 'subject-modal'='student-subject-modal'
    'week-modal'='student-week-modal'; 'notif-modal'='student-notif-modal'
    'homework-modal'='student-homework-modal'; 'settings-modal'='student-settings-modal'
}
$sFuncMap = @{
    'closeProfileModal()'='closeStudentProfileModal()'; 'closeSubjectModal()'='closeStudentSubjectModal()'
    'closeWeekModal()'='closeStudentWeekModal()'; 'closeNotificationsModal()'='closeStudentNotifModal()'
    'closeHomeworkModal()'='closeStudentHomeworkModal()'; 'closeSettingsModal()'='closeStudentSettingsModal()'
    'submitHomework()'='studentSubmitHomework()'
}
foreach ($sm in $sModals) {
    $h = Extract-HTML $src.student ([regex]$sm.pattern)
    if ($h) {
        $h = $h -replace "id=`"$($sm.idFrom)`"", "id=`"$($sm.idTo)`""
        foreach ($kc in $sClassMap.Keys) { $h = $h -replace "class=`"$kc`"", "class=`"$($sClassMap[$kc])`"" }
        foreach ($kf in $sFuncMap.Keys) { $h = $h -replace [regex]::Escape($kf), $sFuncMap[$kf] }
        $h = $h -replace 'onsubmit="sendSubjectMessage\(event\)"', 'onsubmit="studentSendSubjectMessage(event)"'
        $h = $h -replace 'changePassword\(event\)', 'changePassword(event)'
        $h = $h -replace 'onclick="setTheme', 'onclick="studentSetTheme'
        $h = $h -replace 'onclick="setLanguage', 'onclick="studentSetLanguage'
        $h = $h -replace 'id="themeLight"', 'id="studentThemeLight"'
        $h = $h -replace 'id="themeDark"', 'id="studentThemeDark"'
        $h = $h -replace 'id="langAr"', 'id="studentLangAr"'
        $h = $h -replace 'id="langEn"', 'id="studentLangEn"'
        $h = $h -replace 'id="currentPass"', 'id="studentCurrentPass"'
        $h = $h -replace 'id="newPass"', 'id="studentNewPass"'
        $h = $h -replace 'id="confirmPass"', 'id="studentConfirmPass"'
        $sModalsList += $h
    }
}

# Now build the merged output
$outLines = New-Object System.Collections.ArrayList

# Header
$outLines.Add($head -replace '</head>', '') | Out-Null
$outLines.Add('<style>') | Out-Null
$outLines.AddRange($css)
$outLines.Add('    </style>') | Out-Null
$outLines.Add('</head>') | Out-Null
$outLines.Add('<body>') | Out-Null
$outLines.Add("") | Out-Null

# Animated BG + Login
$outLines.Add($bg) | Out-Null
$outLines.Add($login) | Out-Null

# Admin section
$outLines.Add($admin) | Out-Null

# Teacher section
$outLines.Add('') | Out-Null
$outLines.Add('    <!-- ===== واجهة الاستاذ ===== -->') | Out-Null
$outLines.Add('    <div id="teacherSection" class="hidden">') | Out-Null
$outLines.Add($teacherBodyHtml) | Out-Null
$outLines.Add('') | Out-Null
foreach ($m in $tModalsList) { $outLines.Add($m) | Out-Null; $outLines.Add('') | Out-Null }
$outLines.Add('    </div>') | Out-Null

# Student section
$outLines.Add('') | Out-Null
$outLines.Add('    <!-- ===== واجهة الطالب ===== -->') | Out-Null
$outLines.Add('    <div id="studentSection" class="hidden">') | Out-Null
$outLines.Add($studentBodyHtml) | Out-Null
$outLines.Add('') | Out-Null
foreach ($m in $sModalsList) { $outLines.Add($m) | Out-Null; $outLines.Add('') | Out-Null }
$outLines.Add('    </div>') | Out-Null

# Admin modals
$outLines.Add('') | Out-Null
$outLines.Add($adminModals) | Out-Null

# Now the JS - we need to use the JS from ayman.html but with handleLogin/logout modified
# Extract the JS from ayman.html
$aymanJs = Extract-HTML $src.ayman ([regex]'<script>(.*?)</script>')
# Modify handleLogin
$aymanJs = $aymanJs -replace "window\.location\.href = 'student\.html'", "// was: window.location.href = 'student.html'`n                document.getElementById('loginSection').classList.add('hidden');`n                document.getElementById('studentSection').classList.remove('hidden');`n                document.querySelector('.animated-bg').style.opacity = '0.3';`n                document.body.classList.add('admin-body');`n                studentRenderSubjects();`n                studentRenderTodaySchedule();`n                studentRenderTodos();`n                studentRenderNotifications();`n                studentRenderWeekTable()"
$aymanJs = $aymanJs -replace "window\.location\.href = 'teacher\.html'", "// was: window.location.href = 'teacher.html'`n                document.getElementById('loginSection').classList.add('hidden');`n                document.getElementById('teacherSection').classList.remove('hidden');`n                document.querySelector('.animated-bg').style.opacity = '0.3';`n                document.body.classList.add('admin-body');`n                populateTeacherSubjects();`n                renderTodaySchedule();`n                renderRecentAssignments()"
$aymanJs = $aymanJs -replace "window\.location\.href = 'parent\.html'", "showToast('قريباً - هذه الخاصية قيد التطوير')"

# Modify logout to hide all sections
$oldLogout = 'function logout\(\) \{[^}]+\}'
$newLogout = "function logout() {
            document.getElementById('adminSection').classList.add('hidden');
            document.getElementById('teacherSection').classList.add('hidden');
            document.getElementById('studentSection').classList.add('hidden');
            document.getElementById('loginSection').classList.remove('hidden');
            document.querySelector('.animated-bg').style.opacity = '1';
            document.body.classList.remove('admin-body');
            document.body.classList.remove('dark-mode');
        }"
$aymanJs = $aymanJs -replace $oldLogout, $newLogout

# Add teacher JS data
$teacherJsRaw = Extract-HTML $src.teacher ([regex]'<script>(.*?)</script>')
# Extract key data sections from teacher JS
$teacherJsParts = @()
# Extract the trEn additions from teacher (they overlap with admin)
# We'll add the teacher-specific data but not duplicating what admin already has

# Actually, let me just extract the key teacher data and functions
$teacherDataMatches = [regex]::Matches($src.teacher, '(const teacherInfo.*?)(?=function populateTeacherSubjects|let currentLang)')
# Skip - too complex. Let me just append the teacher JS after the admin JS

# Instead, let's build the full merged JS by including teacher and student data in the combined script
# The ayman.html already has handleLogin and logout modified above.
# We need to add teacher-specific and student-specific data/functions after the admin JS

$outLines.Add('') | Out-Null
$outLines.Add('    <script>') | Out-Null
$outLines.Add($aymanJs) | Out-Null

# Read teacher JS and student JS from files (pre-built)
$teacherExtra = [System.IO.File]::ReadAllText("C:\ayman\teacher-js-extra.txt")
$studentExtra = [System.IO.File]::ReadAllText("C:\ayman\student-js-extra.txt")
if ($teacherExtra) { $outLines.Add($teacherExtra) | Out-Null }
if ($studentExtra) { $outLines.Add($studentExtra) | Out-Null }

$outLines.Add('    </script>') | Out-Null
$outLines.Add('') | Out-Null
$outLines.Add('</body>') | Out-Null
$outLines.Add('</html>') | Out-Null

# Write output
[System.IO.File]::WriteAllLines("C:\ayman\ayman.html", $outLines.ToArray(), [System.Text.Encoding]::UTF8)
Write-Host "Merge complete! Output: C:\ayman\ayman.html"
$len = (Get-Content "C:\ayman\ayman.html" | Measure-Object -Line).Lines
Write-Host "Total lines: $len"
