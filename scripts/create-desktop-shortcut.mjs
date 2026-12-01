import { execFileSync } from 'child_process';
import fs from 'fs';
import path from 'path';

if (process.platform !== 'win32') {
  console.log('[INFO] El acceso directo de escritorio automático solo aplica para Windows.');
  process.exit(0);
}

const projectRoot = process.cwd();
const startBat = path.join(projectRoot, 'start.bat');
const iconPng = path.join(projectRoot, 'public', 'icon-512.png');
const iconIco = path.join(projectRoot, 'public', 'mototaller.ico');
const fallbackIco = path.join(projectRoot, 'src', 'app', 'favicon.ico');

const chosenIcon = fs.existsSync(iconIco)
  ? iconIco
  : fs.existsSync(fallbackIco)
    ? fallbackIco
    : null;

if (!fs.existsSync(startBat)) {
  console.error('[ERROR] No se encontró start.bat en:', startBat);
  process.exit(1);
}

// Script PowerShell seguro para crear MotoTaller POS.lnk en el Escritorio real (soporta OneDrive Desktop)
const psScript = `
$ErrorActionPreference = 'Stop'
$desktop = [Environment]::GetFolderPath('Desktop')
$shortcutPath = Join-Path $desktop 'MotoTaller POS.lnk'
$wsh = New-Object -ComObject WScript.Shell
$sc = $wsh.CreateShortcut($shortcutPath)
$sc.TargetPath = '${startBat.replace(/'/g, "''")}'
$sc.WorkingDirectory = '${projectRoot.replace(/'/g, "''")}'
$sc.WindowStyle = 7
$sc.Description = 'Iniciar MotoTaller POS y abrir navegador automaticamente'
${chosenIcon ? `$sc.IconLocation = '${chosenIcon.replace(/'/g, "''")},0'` : ''}
$sc.Save()
Write-Output $shortcutPath
`;

try {
  const encoded = Buffer.from(psScript, 'utf16le').toString('base64');
  const createdPath = execFileSync(
    'powershell.exe',
    ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', encoded],
    { encoding: 'utf-8' }
  ).trim();

  console.log('[OK] Acceso directo creado en el Escritorio:', createdPath);
} catch (err) {
  console.error('[ERROR] No se pudo crear el acceso directo:', err?.message || err);
  process.exit(1);
}
