#!/usr/bin/env node

const fs = require('fs');
const path = require('path');

const VERSION = "1.0.0";
const ARGS = process.argv.slice(2);
const COMMAND = ARGS[0];

// Paths
const BIN_DIR = __dirname;
const ROOT_DIR = path.resolve(BIN_DIR, '..');
const TEMPLATE_DIR = path.join(ROOT_DIR, 'template', 'ai-powers');
const TARGET_DIR = path.join(process.cwd(), '.ai-powers');

// --- Helpers ---

function writeLogo() {
    console.log('\x1b[36m    __\x1b[0m');
    console.log('\x1b[36m   / /  ____  ____ _      _____  __________\x1b[0m');
    console.log('\x1b[36m  / /  / __ \\/ __ \\ | /| / / _ \\/ ___/ ___/\x1b[0m');
    console.log('\x1b[36m / /  / /_/ / /_/ / |/ |/ /  __/ /  (__  )\x1b[0m');
    console.log('\x1b[36m/_/  / .___/\\____/|__/|__/\\___/_/  /____/\x1b[0m');
    console.log('\x1b[36m    /_/\x1b[0m');
    console.log('');
}

function writeHelp() {
    writeLogo();
    console.log('\x1b[36mUsage: ai-powers <command> [options]\x1b[0m');
    console.log('');
    console.log('\x1b[33mCommands:\x1b[0m');
    console.log('  \x1b[32minit    \x1b[0m  Initialize AI Powers in the current directory');
    console.log('  \x1b[32mclear   \x1b[0m  Remove AI Powers from the current directory');
    console.log('  \x1b[32minfo    \x1b[0m  Show system paths and configuration');
    console.log('  \x1b[32mversion \x1b[0m  Show version information');
    console.log('');
    console.log('\x1b[33mOptions:\x1b[0m');
    console.log('  --version, -v   Show version');
    console.log('  --help, -h      Show this help message');
}

function getLevenshteinDistance(s, t) {
    const n = s.length;
    const m = t.length;
    if (n === 0) return m;
    if (m === 0) return n;

    // Create matrix
    const d = Array(n + 1).fill(null).map(() => Array(m + 1).fill(null));

    for (let i = 0; i <= n; i++) d[i][0] = i;
    for (let j = 0; j <= m; j++) d[0][j] = j;

    for (let i = 1; i <= n; i++) {
        for (let j = 1; j <= m; j++) {
            const cost = t[j - 1] === s[i - 1] ? 0 : 1;
            d[i][j] = Math.min(
                d[i - 1][j] + 1,       // deletion
                d[i][j - 1] + 1,       // insertion
                d[i - 1][j - 1] + cost // substitution
            );
        }
    }
    return d[n][m];
}

function suggestCommand(typo) {
    const validCommands = ['init', 'clear', 'info', 'version', 'help'];
    let bestMatch = null;
    let minDist = Infinity;

    for (const cmd of validCommands) {
        const dist = getLevenshteinDistance(typo, cmd);
        if (dist < minDist) {
            minDist = dist;
            bestMatch = cmd;
        }
    }

    if (minDist <= 2) {
        return bestMatch;
    }
    return null;
}

// --- Main Logic ---

if (!COMMAND) {
    writeHelp();
    process.exit(0);
}

// Regex matching for consistency with PS script
if (/^(init)$/i.test(COMMAND)) {
    console.log('Initializing AI Powers...');
    try {
        if (!fs.existsSync(TEMPLATE_DIR)) {
            console.error('\x1b[31mError: Template directory not found at ' + TEMPLATE_DIR + '\x1b[0m');
            process.exit(1);
        }
        
        fs.mkdirSync(TARGET_DIR, { recursive: true });
        // Recursive copy (Node 16.7+)
        fs.cpSync(TEMPLATE_DIR, TARGET_DIR, { recursive: true, force: true });
        
        console.log('\x1b[32m[======] Installed ai-powers\x1b[0m');
        console.log('\x1b[32mHappy coding.\x1b[0m');
    } catch (err) {
        console.error('\x1b[31mError during initialization:\x1b[0m', err.message);
        process.exit(1);
    }
} else if (/^(clear)$/i.test(COMMAND)) {
    console.log('Clearing AI Powers...');
    try {
        if (fs.existsSync(TARGET_DIR)) {
            fs.rmSync(TARGET_DIR, { recursive: true, force: true });
            console.log('\x1b[32m[======] Cleared .ai-powers\x1b[0m');
        } else {
            console.log('\x1b[33mNo .ai-powers directory found.\x1b[0m');
        }
    } catch (err) {
        console.error('\x1b[31mError clearing directory:\x1b[0m', err.message);
        process.exit(1);
    }
} else if (/^(-v|--version|version)$/i.test(COMMAND)) {
    writeLogo();
    console.log('\x1b[32mAI Powers System v' + VERSION + '\x1b[0m');
    console.log('');
    console.log('\x1b[90mPowered by and originally from:\x1b[0m');
    console.log('  \x1b[90m- https://github.com/nextlevelbuilder/ui-ux-pro-max-skill\x1b[0m');
    console.log('  \x1b[90m- https://github.com/vudovn/antigravity-kit\x1b[0m');
    console.log('');
    console.log('\x1b[35mMade with ❤️ by Just Elson Development Labs at justelson.site\x1b[0m');
} else if (/^(info)$/i.test(COMMAND)) {
    writeLogo();
    console.log('\x1b[36mAI Powers System Info\x1b[0m');
    console.log('---------------------');
    console.log('Home:    ' + ROOT_DIR);
    console.log('Bin:     ' + BIN_DIR);
    console.log('Template: ' + TEMPLATE_DIR);
    console.log('Version: ' + VERSION);
    console.log('');
    console.log('\x1b[33mCredits:\x1b[0m');
    console.log('  Origin: https://github.com/vudovn/antigravity-kit');
    console.log('  Skills: https://github.com/nextlevelbuilder/ui-ux-pro-max-skill');
    console.log('  Vendor: Just Elson Development Labs (justelson.site)');
} else if (/^(-h|--help|help)$/i.test(COMMAND)) {
    writeHelp();
} else {
    console.error('\x1b[31mUnknown command: \'' + COMMAND + '\'\x1b[0m');
    const suggestion = suggestCommand(COMMAND);
    if (suggestion) {
        console.log('\x1b[33mDid you mean \'' + suggestion + '\'?\x1b[0m');
    }
    process.exit(1);
}
