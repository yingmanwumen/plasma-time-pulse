.pragma library

function pad2(n) {
    return n < 10 ? "0" + n : "" + n;
}

function clamp01(v) {
    if (v < 0) return 0;
    if (v > 1) return 1;
    return v;
}

function isLeapYear(year) {
    return (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
}

function parseTimeMinutes(str) {
    if (typeof str !== "string") return -1;
    var m = /^(\d{1,2}):(\d{2})$/.exec(str.trim());
    if (!m) return -1;
    var h = parseInt(m[1], 10);
    var min = parseInt(m[2], 10);
    if (h < 0 || h > 23 || min < 0 || min > 59) return -1;
    return h * 60 + min;
}

function formatMinutesHHMM(totalMinutes) {
    var clamped = Math.max(0, Math.min(1439, Math.floor(totalMinutes)));
    return pad2(Math.floor(clamped / 60)) + ":" + pad2(clamped % 60);
}

function parseUtcOffsetMinutes(str) {
    if (typeof str !== "string") return null;
    var s = str.trim().toUpperCase();
    if (s === "UTC" || s === "GMT" || s === "Z" || s === "UTC±00:00" || s === "UTC+00:00" || s === "UTC-00:00") {
        return 0;
    }
    var m = /^(?:UTC|GMT)([+-])(\d{1,2})(?::?(\d{2}))?$/.exec(s);
    if (!m) return null;
    var sign = m[1] === "-" ? -1 : 1;
    var h = parseInt(m[2], 10);
    var min = m[3] ? parseInt(m[3], 10) : 0;
    if (h > 14 || min > 59) return null;
    return sign * (h * 60 + min);
}

var COMMON_TIMEZONES = [
    "UTC",
    "Asia/Shanghai",
    "Asia/Hong_Kong",
    "Asia/Taipei",
    "Asia/Tokyo",
    "Asia/Seoul",
    "Asia/Singapore",
    "Asia/Kolkata",
    "Europe/London",
    "Europe/Paris",
    "Europe/Berlin",
    "America/New_York",
    "America/Chicago",
    "America/Los_Angeles",
    "Australia/Sydney",
    "Pacific/Auckland"
];

function resolveLang(setting, localeName) {
    if (setting === "zh" || setting === "en" || setting === "ja" || setting === "fr") {
        return setting;
    }
    var loc = (localeName || "").toLowerCase();
    if (loc.indexOf("zh") === 0) return "zh";
    if (loc.indexOf("ja") === 0) return "ja";
    if (loc.indexOf("fr") === 0) return "fr";
    return "en";
}

var LOCALES = {
    zh: {
        weekdays: ["周日", "周一", "周二", "周三", "周四", "周五", "周六"],
        months: ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"],
        labels: { work: "下班", day: "今天", week: "本周", month: "本月", year: "今年" },
        formatDate: function(y, m, d, wd) {
            return y + "年" + (m + 1) + "月" + d + "日 · " + this.weekdays[wd];
        },
        formatWeekProgress: function(wd, idx) {
            return this.weekdays[wd] + " · " + idx + "/7天";
        },
        formatMonthProgress: function(m, d, total) {
            return this.months[m] + " · " + d + "/" + total + "天";
        },
        formatYearProgress: function(y, doy, total) {
            return y + " · " + doy + "/" + total + "天";
        },
        formatRemHM: function(h, min) {
            if (h > 0 && min > 0) return "剩 " + h + "h " + min + "m";
            if (h > 0) return "剩 " + h + "h";
            return "剩 " + min + "m";
        },
        formatRemDH: function(days, hours) {
            if (days > 0 && hours > 0) return "剩 " + days + "天 " + hours + "h";
            return "剩 " + days + "天";
        },
        config: {
            languageLabel: "语言 / Language:",
            autoOption: "自动跟随系统 (Auto)",
            colorLabel: "配色主题:",
            colorOptions: [
                "霓虹渐变 (Vivid)",
                "跟随系统主题色 (System)",
                "极简黑白 (Monochrome)",
                "Catppuccin Mocha",
                "Nord",
                "Tokyo Night",
                "Dracula",
                "Gruvbox Dark",
                "Rosé Pine"
            ],
            detailLabel: "详情显示:",
            detailOptions: ["天数进度 + 剩余时间", "仅天数进度", "仅剩余时间", "隐藏（极简模式）"],
            headerLabel: "顶部栏:",
            headerCheck: "显示当前日期与时间",
            weekStartLabel: "每周起始:",
            weekStartCheck: "以周一作为一周第一天（取消则为周日）",
            decimalLabel: "百分比小数位:",
            barHeightLabel: "进度条粗细 (px):",
            cornerRadiusLabel: "卡片圆角 (px):",
            bgOpacityLabel: "背景不透明度 (%):",
            refreshLabel: "刷新间隔:",
            refreshOptions: ["1 秒", "5 秒", "10 秒", "30 秒", "1 分钟", "5 分钟"],
            workLabel: "下班进度:",
            workCheck: "在工作日（周一至周五）上班时间内显示下班进度条",
            workStartLabel: "上班时间:",
            workEndLabel: "下班时间:",
            workInvalidHint: "下班时间需晚于上班时间",
            timeZoneLabel: "时区:",
            timeZoneSystem: "跟随系统时区 (System)",
            timeZoneCustom: "自定义 (IANA / UTC±HH:MM)...",
            timeZoneCustomLabel: "自定义时区:",
            timeZonePlaceholder: "例如 Asia/Tokyo 或 UTC+08:00",
            timeZoneInvalid: "无效时区，已回退到系统时区",
            holidayLabel: "节日特效:",
            holidayCheck: "在节日期间自动启用特效（跨年、元旦、春节、端午、万圣节、圣诞节）",
            nyeCountdownPrefix: "跨年倒计时 · "
        }
    },
    en: {
        weekdays: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"],
        months: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
        labels: { work: "Workday", day: "Today", week: "This Week", month: "This Month", year: "This Year" },
        formatDate: function(y, m, d, wd) {
            return this.weekdays[wd] + ", " + this.months[m] + " " + d + ", " + y;
        },
        formatWeekProgress: function(wd, idx) {
            return this.weekdays[wd] + " · Day " + idx + "/7";
        },
        formatMonthProgress: function(m, d, total) {
            return this.months[m] + " · Day " + d + "/" + total;
        },
        formatYearProgress: function(y, doy, total) {
            return y + " · Day " + doy + "/" + total;
        },
        formatRemHM: function(h, min) {
            if (h > 0 && min > 0) return h + "h " + min + "m left";
            if (h > 0) return h + "h left";
            return min + "m left";
        },
        formatRemDH: function(days, hours) {
            if (days > 0 && hours > 0) return days + "d " + hours + "h left";
            return days + "d left";
        },
        config: {
            languageLabel: "Language:",
            autoOption: "Auto (System)",
            colorLabel: "Color theme:",
            colorOptions: [
                "Vivid Gradient",
                "System Accent",
                "Monochrome",
                "Catppuccin Mocha",
                "Nord",
                "Tokyo Night",
                "Dracula",
                "Gruvbox Dark",
                "Rosé Pine"
            ],
            detailLabel: "Details:",
            detailOptions: ["Progress + Remaining", "Progress only", "Remaining only", "Hidden (Minimal)"],
            headerLabel: "Header:",
            headerCheck: "Show current date and time",
            weekStartLabel: "Week starts:",
            weekStartCheck: "Start week on Monday (uncheck for Sunday)",
            decimalLabel: "Decimal places:",
            barHeightLabel: "Bar thickness (px):",
            cornerRadiusLabel: "Card corner radius (px):",
            bgOpacityLabel: "Background opacity (%):",
            refreshLabel: "Refresh interval:",
            refreshOptions: ["1 sec", "5 sec", "10 sec", "30 sec", "1 min", "5 min"],
            workLabel: "Workday:",
            workCheck: "Show off-work progress during weekday work hours (Mon–Fri)",
            workStartLabel: "Work start:",
            workEndLabel: "Work end:",
            workInvalidHint: "End time must be after start time",
            timeZoneLabel: "Time zone:",
            timeZoneSystem: "System Time Zone",
            timeZoneCustom: "Custom (IANA / UTC±HH:MM)...",
            timeZoneCustomLabel: "Custom zone:",
            timeZonePlaceholder: "e.g. Asia/Tokyo or UTC+08:00",
            timeZoneInvalid: "Invalid time zone (falling back to system)",
            holidayLabel: "Holiday effects:",
            holidayCheck: "Enable seasonal effects on holidays (NYE, New Year, Spring Festival, Dragon Boat, Halloween, Christmas)",
            nyeCountdownPrefix: "New Year in "
        }
    },
    ja: {
        weekdays: ["日", "月", "火", "水", "木", "金", "土"],
        months: ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"],
        labels: { work: "退勤", day: "今日", week: "今週", month: "今月", year: "今年" },
        formatDate: function(y, m, d, wd) {
            return y + "年" + (m + 1) + "月" + d + "日 (" + this.weekdays[wd] + ")";
        },
        formatWeekProgress: function(wd, idx) {
            return this.weekdays[wd] + " · " + idx + "/7日目";
        },
        formatMonthProgress: function(m, d, total) {
            return this.months[m] + " · " + d + "/" + total + "日";
        },
        formatYearProgress: function(y, doy, total) {
            return y + "年 · " + doy + "/" + total + "日";
        },
        formatRemHM: function(h, min) {
            if (h > 0 && min > 0) return "残り " + h + "h " + min + "m";
            if (h > 0) return "残り " + h + "h";
            return "残り " + min + "m";
        },
        formatRemDH: function(days, hours) {
            if (days > 0 && hours > 0) return "残り " + days + "日 " + hours + "h";
            return "残り " + days + "日";
        },
        config: {
            languageLabel: "言語 / Language:",
            autoOption: "自動 (システム設定)",
            colorLabel: "カラーテーマ:",
            colorOptions: [
                "ビビッド (Vivid)",
                "システムアクセント (System)",
                "モノクロ (Monochrome)",
                "Catppuccin Mocha",
                "Nord",
                "Tokyo Night",
                "Dracula",
                "Gruvbox Dark",
                "Rosé Pine"
            ],
            detailLabel: "詳細表示:",
            detailOptions: ["経過日数 + 残り時間", "経過日数のみ", "残り時間のみ", "非表示（ミニマル）"],
            headerLabel: "ヘッダー:",
            headerCheck: "現在の日付と時刻を表示",
            weekStartLabel: "週の開始:",
            weekStartCheck: "月曜始まり（オフで日曜始まり）",
            decimalLabel: "小数点以下の桁数:",
            barHeightLabel: "バーの太さ (px):",
            cornerRadiusLabel: "角丸の半径 (px):",
            bgOpacityLabel: "背景の不透明度 (%):",
            refreshLabel: "更新間隔:",
            refreshOptions: ["1 秒", "5 秒", "10 秒", "30 秒", "1 分", "5 分"],
            workLabel: "退勤進捗:",
            workCheck: "平日（月〜金）の勤務時間中に退勤バーを表示",
            workStartLabel: "始業時刻:",
            workEndLabel: "終業時刻:",
            workInvalidHint: "終業時刻は始業時刻より後にしてください",
            timeZoneLabel: "タイムゾーン:",
            timeZoneSystem: "システム設定に従う (System)",
            timeZoneCustom: "カスタム (IANA / UTC±HH:MM)...",
            timeZoneCustomLabel: "カスタム:",
            timeZonePlaceholder: "例: Asia/Tokyo または UTC+09:00",
            timeZoneInvalid: "無効なタイムゾーンです（システム設定を使用）",
            holidayLabel: "ホリデー演出:",
            holidayCheck: "祝日期間中に季節エフェクトを有効化（年越し・元日・春節・端午・ハロウィン・クリスマス）",
            nyeCountdownPrefix: "年越しまで "
        }
    },
    fr: {
        weekdays: ["dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam."],
        months: ["janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc."],
        labels: { work: "Travail", day: "Aujourd'hui", week: "Cette semaine", month: "Ce mois", year: "Cette année" },
        formatDate: function(y, m, d, wd) {
            return this.weekdays[wd] + " " + d + " " + this.months[m] + " " + y;
        },
        formatWeekProgress: function(wd, idx) {
            return this.weekdays[wd] + " · J " + idx + "/7";
        },
        formatMonthProgress: function(m, d, total) {
            return this.months[m] + " · " + d + "/" + total + " j";
        },
        formatYearProgress: function(y, doy, total) {
            return y + " · " + doy + "/" + total + " j";
        },
        formatRemHM: function(h, min) {
            if (h > 0 && min > 0) return "reste " + h + "h " + min + "m";
            if (h > 0) return "reste " + h + "h";
            return "reste " + min + "m";
        },
        formatRemDH: function(days, hours) {
            if (days > 0 && hours > 0) return "reste " + days + "j " + hours + "h";
            return "reste " + days + "j";
        },
        config: {
            languageLabel: "Langue / Language :",
            autoOption: "Auto (Système)",
            colorLabel: "Thème de couleur :",
            colorOptions: [
                "Dégradé vif (Vivid)",
                "Couleur du système (System)",
                "Monochrome",
                "Catppuccin Mocha",
                "Nord",
                "Tokyo Night",
                "Dracula",
                "Gruvbox Dark",
                "Rosé Pine"
            ],
            detailLabel: "Détails :",
            detailOptions: ["Progression + Restant", "Progression uniquement", "Restant uniquement", "Masqué (Minimal)"],
            headerLabel: "En-tête :",
            headerCheck: "Afficher la date et l'heure",
            weekStartLabel: "Début de semaine :",
            weekStartCheck: "Commencer la semaine le lundi (sinon dimanche)",
            decimalLabel: "Décimales :",
            barHeightLabel: "Épaisseur des barres (px) :",
            cornerRadiusLabel: "Rayon des coins (px) :",
            bgOpacityLabel: "Opacité de l'arrière-plan (%) :",
            refreshLabel: "Fréquence de mise à jour :",
            refreshOptions: ["1 s", "5 s", "10 s", "30 s", "1 min", "5 min"],
            workLabel: "Journée :",
            workCheck: "Afficher la barre de travail en semaine (lun–ven)",
            workStartLabel: "Début :",
            workEndLabel: "Fin :",
            workInvalidHint: "L'heure de fin doit être après le début",
            timeZoneLabel: "Fuseau horaire :",
            timeZoneSystem: "Fuseau du système (System)",
            timeZoneCustom: "Personnalisé (IANA / UTC±HH:MM)...",
            timeZoneCustomLabel: "Fuseau :",
            timeZonePlaceholder: "ex. Europe/Paris ou UTC+01:00",
            timeZoneInvalid: "Fuseau invalide (retour au système)",
            holidayLabel: "Effets festifs :",
            holidayCheck: "Activer les effets lors des fêtes (Réveillon, Nouvel An, Printemps, Bateaux-Dragons, Halloween, Noël)",
            nyeCountdownPrefix: "Nouvel An dans "
        }
    }
};

var THEMES = {
    colorful: {
        bg: null,
        text: null,
        border: null,
        track: null,
        bars: [
            ["#38BDF8", "#3B82F6"],
            ["#34D399", "#10B981"],
            ["#FBBF24", "#F97316"],
            ["#C084FC", "#EC4899"],
            ["#FB7185", "#F43F5E"]
        ]
    },
    system: {
        bg: null,
        text: null,
        border: null,
        track: null,
        bars: null
    },
    monochrome: {
        bg: null,
        text: null,
        border: null,
        track: null,
        monochrome: true,
        bars: null
    },
    catppuccin: {
        bg: "#1E1E2E",
        text: "#CDD6F4",
        border: "#45475A",
        track: "#313244",
        bars: [
            ["#74C7EC", "#89B4FA"],
            ["#A6E3A1", "#94E2D5"],
            ["#F9E2AF", "#FAB387"],
            ["#CBA6F7", "#F5C2E7"],
            ["#F38BA8", "#EBA0AC"]
        ]
    },
    nord: {
        bg: "#2E3440",
        text: "#ECEFF4",
        border: "#4C566A",
        track: "#3B4252",
        bars: [
            ["#8FBCBB", "#88C0D0"],
            ["#A3BE8C", "#8FBCBB"],
            ["#EBCB8B", "#D08770"],
            ["#B48EAD", "#BF616A"],
            ["#BF616A", "#D08770"]
        ]
    },
    tokyonight: {
        bg: "#1A1B26",
        text: "#C0CAF5",
        border: "#414868",
        track: "#292E42",
        bars: [
            ["#7DCFFF", "#7AA2F7"],
            ["#73DACA", "#9ECE6A"],
            ["#E0AF68", "#FF9E64"],
            ["#BB9AF7", "#F7768E"],
            ["#F7768E", "#FF9E64"]
        ]
    },
    dracula: {
        bg: "#282A36",
        text: "#F8F8F2",
        border: "#6272A4",
        track: "#44475A",
        bars: [
            ["#8BE9FD", "#62B6F5"],
            ["#50FA7B", "#3CE09B"],
            ["#F1FA8C", "#FFB86C"],
            ["#BD93F9", "#FF79C6"],
            ["#FF5555", "#FF79C6"]
        ]
    },
    gruvbox: {
        bg: "#282828",
        text: "#EBDBB2",
        border: "#504945",
        track: "#3C3836",
        bars: [
            ["#8EC07C", "#83A598"],
            ["#B8BB26", "#98971A"],
            ["#FABD2F", "#FE8019"],
            ["#D3869B", "#FB4934"],
            ["#FB4934", "#CC241D"]
        ]
    },
    rosepine: {
        bg: "#191724",
        text: "#E0DEF4",
        border: "#403D52",
        track: "#26233A",
        bars: [
            ["#9CCFD8", "#31748F"],
            ["#9CCFD8", "#C4A7E7"],
            ["#F6C177", "#EA9A97"],
            ["#C4A7E7", "#EB6F92"],
            ["#EB6F92", "#EA9A97"]
        ]
    }
};

function getTheme(mode) {
    return THEMES[mode] || THEMES.colorful;
}

function getLocale(lang) {
    return LOCALES[lang] || LOCALES.en;
}

function getConfigStrings(lang) {
    return getLocale(lang).config;
}

function resolveShiftedDate(now, tzOffsetMinutes) {
    var offMin = (typeof tzOffsetMinutes === "number" && isFinite(tzOffsetMinutes))
        ? tzOffsetMinutes
        : -now.getTimezoneOffset();
    return new Date(now.getTime() + offMin * 60000);
}

var CNY_DATES = {
    2024: [2, 10], 2025: [1, 29], 2026: [2, 17], 2027: [2, 6],
    2028: [1, 26], 2029: [2, 13], 2030: [2, 3],  2031: [1, 23],
    2032: [2, 11], 2033: [1, 31], 2034: [2, 19], 2035: [2, 8],
    2036: [1, 28], 2037: [2, 15], 2038: [2, 4],  2039: [1, 24],
    2040: [2, 12]
};

var DRAGON_BOAT_DATES = {
    2024: [6, 10], 2025: [5, 31], 2026: [6, 19], 2027: [6, 9],
    2028: [5, 28], 2029: [6, 16], 2030: [6, 5],  2031: [6, 24],
    2032: [6, 12], 2033: [6, 1],  2034: [6, 20], 2035: [6, 10]
};

function dayDiffFromTable(y, m, d, table) {
    var todayUtc = Date.UTC(y, m, d);
    var years = [y, y + 1];
    for (var i = 0; i < years.length; i++) {
        var entry = table[years[i]];
        if (!entry) continue;
        var targetUtc = Date.UTC(years[i], entry[0] - 1, entry[1]);
        var diff = Math.round((todayUtc - targetUtc) / 86400000);
        if (Math.abs(diff) <= 10) return diff;
    }
    return 999;
}

function getActiveHoliday(now, tzOffsetMinutes, enabled) {
    if (!enabled) return "";
    var s = resolveShiftedDate(now, tzOffsetMinutes);
    var y = s.getUTCFullYear();
    var m = s.getUTCMonth(); // 0-indexed
    var d = s.getUTCDate();

    // New Year's Eve (Dec 31)
    if (m === 11 && d === 31) return "newyear_eve";
    // New Year's Day (Jan 1–2)
    if (m === 0 && (d === 1 || d === 2)) return "newyear";
    // Christmas (Dec 24–26)
    if (m === 11 && d >= 24 && d <= 26) return "christmas";
    // Halloween (Oct 30–31)
    if (m === 9 && (d === 30 || d === 31)) return "halloween";
    // Spring Festival (Chinese New Year's Eve through Day 6: -1 .. +5)
    var cnyDiff = dayDiffFromTable(y, m, d, CNY_DATES);
    if (cnyDiff >= -1 && cnyDiff <= 5) return "spring_festival";
    // Dragon Boat Festival (Eve through Day +1: -1 .. +1)
    var dbDiff = dayDiffFromTable(y, m, d, DRAGON_BOAT_DATES);
    if (dbDiff >= -1 && dbDiff <= 1) return "dragon_boat";

    return "";
}

function getHolidayBorderColor(holiday) {
    if (holiday === "newyear_eve") return "#FCD34D";
    if (holiday === "newyear") return "#FBBF24";
    if (holiday === "spring_festival") return "#F87171";
    if (holiday === "dragon_boat") return "#34D399";
    if (holiday === "halloween") return "#A855F7";
    if (holiday === "christmas") return "#FCD34D";
    return null;
}

function getNewYearCountdown(now, tzOffsetMinutes, lang) {
    var s = resolveShiftedDate(now, tzOffsetMinutes);
    var y = s.getUTCFullYear();
    var nextYearUtc = Date.UTC(y + 1, 0, 1, 0, 0, 0, 0);
    var remSec = Math.max(0, Math.ceil((nextYearUtc - s.getTime()) / 1000));
    var h = Math.floor(remSec / 3600);
    var min = Math.floor((remSec % 3600) / 60);
    var sec = remSec % 60;
    var L = getLocale(lang);
    return {
        targetYear: y + 1,
        remainingSeconds: remSec,
        isFinalHour: remSec <= 3600,
        text: L.config.nyeCountdownPrefix + pad2(h) + ":" + pad2(min) + ":" + pad2(sec)
    };
}

function formatHeader(now, lang, tzOffsetMinutes, tzTag) {
    var L = getLocale(lang);
    var s = resolveShiftedDate(now, tzOffsetMinutes);
    var y = s.getUTCFullYear();
    var m = s.getUTCMonth();
    var d = s.getUTCDate();
    var wd = s.getUTCDay();
    var timeStr = pad2(s.getUTCHours()) + ":" + pad2(s.getUTCMinutes());
    if (tzTag) {
        timeStr = timeStr + " " + tzTag;
    }
    return {
        dateText: L.formatDate(y, m, d, wd),
        timeText: timeStr
    };
}

function formatRemainingDay(ms, L) {
    var totalMinutes = Math.max(0, Math.ceil(ms / 60000));
    var h = Math.floor(totalMinutes / 60);
    var min = totalMinutes % 60;
    return L.formatRemHM(h, min);
}

function formatRemainingDays(ms, showHoursThreshold, L) {
    var totalHours = Math.max(0, Math.floor(ms / 3600000));
    var days = Math.floor(totalHours / 24);
    var hours = totalHours % 24;
    if (days < showHoursThreshold) {
        if (days > 0) return L.formatRemDH(days, hours);
        return formatRemainingDay(ms, L);
    }
    return L.formatRemDH(days, 0);
}

var _boundaryCache = null;

function getBoundaries(y, m, d, wd, weekStartsMonday) {
    if (_boundaryCache &&
        _boundaryCache.y === y &&
        _boundaryCache.m === m &&
        _boundaryCache.d === d &&
        _boundaryCache.weekStartsMonday === weekStartsMonday) {
        return _boundaryCache;
    }

    var dayStart = Date.UTC(y, m, d, 0, 0, 0, 0);
    var dayEnd = Date.UTC(y, m, d + 1, 0, 0, 0, 0);

    var dowOffset = weekStartsMonday ? ((wd + 6) % 7) : wd;
    var weekStart = Date.UTC(y, m, d - dowOffset, 0, 0, 0, 0);
    var weekEnd = Date.UTC(y, m, d - dowOffset + 7, 0, 0, 0, 0);

    var monthStart = Date.UTC(y, m, 1, 0, 0, 0, 0);
    var monthEnd = Date.UTC(y, m + 1, 1, 0, 0, 0, 0);
    var daysInMonth = new Date(Date.UTC(y, m + 1, 0)).getUTCDate();

    var yearStart = Date.UTC(y, 0, 1, 0, 0, 0, 0);
    var yearEnd = Date.UTC(y + 1, 0, 1, 0, 0, 0, 0);
    var daysInYear = isLeapYear(y) ? 366 : 365;
    var dayOfYear = Math.floor((Date.UTC(y, m, d) - Date.UTC(y, 0, 1)) / 86400000) + 1;

    _boundaryCache = {
        y: y, m: m, d: d, weekStartsMonday: weekStartsMonday,
        dayStart: dayStart, daySpan: dayEnd - dayStart, dayEnd: dayEnd,
        weekStart: weekStart, weekSpan: weekEnd - weekStart, weekEnd: weekEnd, weekDayIndex: dowOffset + 1,
        monthStart: monthStart, monthSpan: monthEnd - monthStart, monthEnd: monthEnd, daysInMonth: daysInMonth,
        yearStart: yearStart, yearSpan: yearEnd - yearStart, yearEnd: yearEnd, daysInYear: daysInYear, dayOfYear: dayOfYear
    };
    return _boundaryCache;
}

function computePeriods(now, weekStartsMonday, lang, tzOffsetMinutes, workConfig) {
    var L = getLocale(lang);
    var s = resolveShiftedDate(now, tzOffsetMinutes);
    var nowMs = s.getTime();
    var y = s.getUTCFullYear();
    var m = s.getUTCMonth();
    var d = s.getUTCDate();
    var wd = s.getUTCDay();
    var h = s.getUTCHours();
    var min = s.getUTCMinutes();
    var B = getBoundaries(y, m, d, wd, weekStartsMonday);

    var dayRatio = clamp01((nowMs - B.dayStart) / B.daySpan);
    var dayRemMs = Math.max(0, B.dayEnd - nowMs);

    var weekRatio = clamp01((nowMs - B.weekStart) / B.weekSpan);
    var weekRemMs = Math.max(0, B.weekEnd - nowMs);

    var monthRatio = clamp01((nowMs - B.monthStart) / B.monthSpan);
    var monthRemMs = Math.max(0, B.monthEnd - nowMs);

    var yearRatio = clamp01((nowMs - B.yearStart) / B.yearSpan);
    var yearRemMs = Math.max(0, B.yearEnd - nowMs);

    var items = [];

    // Optional workday (off-work) progress bar: Mon–Fri during work hours only
    if (workConfig && workConfig.enabled && wd >= 1 && wd <= 5) {
        var startMin = parseTimeMinutes(workConfig.start);
        var endMin = parseTimeMinutes(workConfig.end);
        if (startMin >= 0 && endMin > startMin) {
            var workStartMs = B.dayStart + startMin * 60000;
            var workEndMs = B.dayStart + endMin * 60000;
            if (nowMs >= workStartMs && nowMs < workEndMs) {
                var workRatio = clamp01((nowMs - workStartMs) / (workEndMs - workStartMs));
                var workRemMs = Math.max(0, workEndMs - nowMs);
                items.push({
                    key: "work",
                    colorIndex: 4,
                    label: L.labels.work,
                    ratio: workRatio,
                    progressText: pad2(h) + ":" + pad2(min) + " / " + formatMinutesHHMM(endMin),
                    remainingText: formatRemainingDay(workRemMs, L)
                });
            }
        }
    }

    items.push(
        {
            key: "day",
            colorIndex: 0,
            label: L.labels.day,
            ratio: dayRatio,
            progressText: pad2(h) + ":" + pad2(min) + " / 24:00",
            remainingText: formatRemainingDay(dayRemMs, L)
        },
        {
            key: "week",
            colorIndex: 1,
            label: L.labels.week,
            ratio: weekRatio,
            progressText: L.formatWeekProgress(wd, B.weekDayIndex),
            remainingText: formatRemainingDays(weekRemMs, 7, L)
        },
        {
            key: "month",
            colorIndex: 2,
            label: L.labels.month,
            ratio: monthRatio,
            progressText: L.formatMonthProgress(m, d, B.daysInMonth),
            remainingText: formatRemainingDays(monthRemMs, 3, L)
        },
        {
            key: "year",
            colorIndex: 3,
            label: L.labels.year,
            ratio: yearRatio,
            progressText: L.formatYearProgress(y, B.dayOfYear, B.daysInYear),
            remainingText: formatRemainingDays(yearRemMs, 3, L)
        }
    );

    return items;
}
