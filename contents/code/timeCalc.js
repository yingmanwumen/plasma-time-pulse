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
        labels: { day: "今天", week: "本周", month: "本月", year: "今年" },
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
            colorLabel: "配色风格:",
            colorOptions: ["多色渐变 (Colorful)", "跟随系统主题色 (System)"],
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
            refreshOptions: ["1 秒", "5 秒", "10 秒", "30 秒", "1 分钟", "5 分钟"]
        }
    },
    en: {
        weekdays: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"],
        months: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
        labels: { day: "Today", week: "This Week", month: "This Month", year: "This Year" },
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
            colorLabel: "Color style:",
            colorOptions: ["Colorful gradient", "System accent"],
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
            refreshOptions: ["1 sec", "5 sec", "10 sec", "30 sec", "1 min", "5 min"]
        }
    },
    ja: {
        weekdays: ["日", "月", "火", "水", "木", "金", "土"],
        months: ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"],
        labels: { day: "今日", week: "今週", month: "今月", year: "今年" },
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
            colorOptions: ["カラフルグラデーション", "システムアクセントカラー"],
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
            refreshOptions: ["1 秒", "5 秒", "10 秒", "30 秒", "1 分", "5 分"]
        }
    },
    fr: {
        weekdays: ["dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam."],
        months: ["janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc."],
        labels: { day: "Aujourd'hui", week: "Cette semaine", month: "Ce mois", year: "Cette année" },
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
            colorLabel: "Style de couleur :",
            colorOptions: ["Dégradé coloré", "Couleur d'accent du système"],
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
            refreshOptions: ["1 s", "5 s", "10 s", "30 s", "1 min", "5 min"]
        }
    }
};

function getLocale(lang) {
    return LOCALES[lang] || LOCALES.en;
}

function getConfigStrings(lang) {
    return getLocale(lang).config;
}

function formatHeader(now, lang) {
    var L = getLocale(lang);
    var y = now.getFullYear();
    var m = now.getMonth();
    var d = now.getDate();
    var wd = now.getDay();
    return {
        dateText: L.formatDate(y, m, d, wd),
        timeText: pad2(now.getHours()) + ":" + pad2(now.getMinutes())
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

    var dayStart = new Date(y, m, d, 0, 0, 0, 0).getTime();
    var dayEnd = new Date(y, m, d + 1, 0, 0, 0, 0).getTime();

    var dowOffset = weekStartsMonday ? ((wd + 6) % 7) : wd;
    var weekStart = new Date(y, m, d - dowOffset, 0, 0, 0, 0).getTime();
    var weekEnd = new Date(y, m, d - dowOffset + 7, 0, 0, 0, 0).getTime();

    var monthStart = new Date(y, m, 1, 0, 0, 0, 0).getTime();
    var monthEnd = new Date(y, m + 1, 1, 0, 0, 0, 0).getTime();
    var daysInMonth = new Date(y, m + 1, 0).getDate();

    var yearStart = new Date(y, 0, 1, 0, 0, 0, 0).getTime();
    var yearEnd = new Date(y + 1, 0, 1, 0, 0, 0, 0).getTime();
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

function computePeriods(now, weekStartsMonday, lang) {
    var L = getLocale(lang);
    var nowMs = now.getTime();
    var y = now.getFullYear();
    var m = now.getMonth();
    var d = now.getDate();
    var wd = now.getDay();
    var B = getBoundaries(y, m, d, wd, weekStartsMonday);

    var dayRatio = clamp01((nowMs - B.dayStart) / B.daySpan);
    var dayRemMs = Math.max(0, B.dayEnd - nowMs);

    var weekRatio = clamp01((nowMs - B.weekStart) / B.weekSpan);
    var weekRemMs = Math.max(0, B.weekEnd - nowMs);

    var monthRatio = clamp01((nowMs - B.monthStart) / B.monthSpan);
    var monthRemMs = Math.max(0, B.monthEnd - nowMs);

    var yearRatio = clamp01((nowMs - B.yearStart) / B.yearSpan);
    var yearRemMs = Math.max(0, B.yearEnd - nowMs);

    return [
        {
            key: "day",
            label: L.labels.day,
            ratio: dayRatio,
            progressText: pad2(now.getHours()) + ":" + pad2(now.getMinutes()) + " / 24:00",
            remainingText: formatRemainingDay(dayRemMs, L),
            startColor: "#38BDF8",
            endColor: "#3B82F6"
        },
        {
            key: "week",
            label: L.labels.week,
            ratio: weekRatio,
            progressText: L.formatWeekProgress(wd, B.weekDayIndex),
            remainingText: formatRemainingDays(weekRemMs, 7, L),
            startColor: "#34D399",
            endColor: "#10B981"
        },
        {
            key: "month",
            label: L.labels.month,
            ratio: monthRatio,
            progressText: L.formatMonthProgress(m, d, B.daysInMonth),
            remainingText: formatRemainingDays(monthRemMs, 3, L),
            startColor: "#FBBF24",
            endColor: "#F97316"
        },
        {
            key: "year",
            label: L.labels.year,
            ratio: yearRatio,
            progressText: L.formatYearProgress(y, B.dayOfYear, B.daysInYear),
            remainingText: formatRemainingDays(yearRemMs, 3, L),
            startColor: "#C084FC",
            endColor: "#EC4899"
        }
    ];
}
