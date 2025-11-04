@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Gerador do Modpack - Pokefrontiers (Forge 1.20.1) - TLauncher

rem ===== Detecta .minecraft do TLauncher / padrao =====
set "TARGET=%APPDATA%\.minecraft"
if exist "%TARGET%\TLauncherProfiles.json" (
  rem ok: pasta de TLauncher padrao
) else (
  if not exist "%TARGET%" (
    echo Nao encontrei %APPDATA%\.minecraft
    set /p TARGET=Digite o caminho COMPLETO da sua .minecraft: 
  )
)

echo =========================================================
echo  Pokefrontiers - Pixelmon Adventure (Forge 1.20.1)
echo  GERADOR DE MODPACK - SEM MODS (.jar)
echo =========================================================
echo.
echo Escolha:
echo   [1] Instalar diretamente na sua .minecraft
echo   [2] Criar pasta no Desktop e gerar um ZIP
echo.
choice /C 12 /N /M "Opcao (1/2): "
set "MODE=%ERRORLEVEL%"
echo.

if "%MODE%"=="2" (
  set "BASE=%USERPROFILE%\Desktop\PokeFrontiers_Pixelmon_Forge1201_Final_NoMods"
  set "OVR=%BASE%\overrides"
  if exist "%BASE%" rd /s /q "%BASE%" >nul 2>&1
  mkdir "%OVR%" >nul 2>&1
  set "OUTZIP=%BASE%.zip"
  echo Criando estrutura em: "%BASE%"
) else (
  set "OVR=%TARGET%"
  echo Instalando em: "%TARGET%"
)

rem ===== Cria diretorios =====
mkdir "%OVR%\config" 2>nul
mkdir "%OVR%\kubejs\startup_scripts" 2>nul
mkdir "%OVR%\kubejs\server_scripts" 2>nul
mkdir "%OVR%\kubejs\client_scripts" 2>nul
mkdir "%OVR%\kubejs\assets\pokefrontiers\lang" 2>nul
mkdir "%OVR%\world\datapacks\pokefrontiers\data\pokefrontiers\functions" 2>nul
mkdir "%OVR%\resourcepacks" 2>nul
mkdir "%OVR%\shaderpacks" 2>nul
mkdir "%OVR%\tools" 2>nul

rem ===== README =====
set "READFILE=%OVR%\..\README_Pokefrontiers.txt"
if "%MODE%"=="2" set "READFILE=%BASE%\README.md"
> "%READFILE%" (
echo # Pokefrontiers - Pixelmon Adventure (Forge 1.20.1) - SEM MODS
echo.
echo Este pacote contem configs, KubeJS, datapacks (hub e dicas) e utilitarios.
echo Nao inclui arquivos .jar dos mods. Baixe seus mods pelo TLauncher/CurseForge/Modrinth.
echo.
echo Como instalar:
echo 1. Copie o conteudo de overrides/ para sua pasta .minecraft (mesclar/substituir).
echo 2. Coloque os .jar dos mods em .minecraft\mods
echo 3. (Opcional) Rode check_mods.bat para conferir se faltou algum mod essencial.
echo 4. Abra o jogo (Forge 1.20.1), crie um mundo novo.
echo 5. No mundo, use: /function pokefrontiers:hub
)

rem ===== KubeJS: idioma (ASCII, sem acentos) =====
> "%OVR%\kubejs\assets\pokefrontiers\lang\pt_br.json" (
echo {
echo   "item.kubejs.region_compass": "Bussola Regional",
echo   "item.kubejs.mystic_key": "Chave Mistica",
echo   "item.kubejs.raid_key": "Chave de Raid",
echo   "item.kubejs.legendary_radar": "Radar de Lendario",
echo   "item.kubejs.region_badge_1": "Insignia da Regiao 1",
echo   "item.kubejs.region_badge_2": "Insignia da Regiao 2",
echo   "item.kubejs.region_badge_3": "Insignia da Regiao 3",
echo   "item.kubejs.region_badge_4": "Insignia da Regiao 4",
echo   "item.kubejs.region_badge_5": "Insignia da Regiao 5"
echo }
)

rem ===== KubeJS: startup (itens)
> "%OVR%\kubejs\startup_scripts\pokefrontiers_startup.js" (
echo // Registro de itens de progressao
echo onEvent('item.registry', event => {
echo   event.create('region_compass').maxStackSize(1).displayName('Bussola Regional');
echo   event.create('mystic_key').displayName('Chave Mistica');
echo   event.create('raid_key').maxStackSize(1).displayName('Chave de Raid');
echo   event.create('legendary_radar').maxStackSize(1).displayName('Radar de Lendario');
echo   for (let i = 1; i <= 5; i++) {
echo     event.create(`region_badge_${i}`).maxStackSize(1).displayName(`Insignia da Regiao ${i}`);
echo   }
echo });
)

rem ===== KubeJS: server (receitas + placeholder de drops)
> "%OVR%\kubejs\server_scripts\pokefrontiers_server.js" (
echo // Receitas gated por insignias
echo onEvent('recipes', event => {
echo   event.shaped('kubejs:raid_key', [' B ','KMK',' B '], {
echo     B: 'kubejs:region_badge_1', K: 'kubejs:mystic_key', M: 'kubejs:region_badge_2'
echo   });
echo   event.shaped('kubejs:legendary_radar', ['GEG','ERE','GEG'], {
echo     G: 'minecraft:gold_ingot', E: 'minecraft:ender_pearl', R: 'minecraft:redstone_block'
echo   });
echo });
echo
echo // Placeholder: conecte aqui o evento de vitoria do Pixelmon para dar recompensas
)

rem ===== KubeJS: client
> "%OVR%\kubejs\client_scripts\pokefrontiers_client.js" (
echo console.info('Pokefrontiers scripts carregados');
)

rem ===== Datapack: hub + tip
> "%OVR%\world\datapacks\pokefrontiers\pack.mcmeta" (
echo { "pack": { "pack_format": 26, "description": "Pokefrontiers datapack (hub + tips)" } }
)
> "%OVR%\world\datapacks\pokefrontiers\data\pokefrontiers\functions\hub.mcfunction" (
echo tellraw @a {"text":"[Pokefrontiers] Hub gerada!","color":"green"}
)
> "%OVR%\world\datapacks\pokefrontiers\data\pokefrontiers\functions\weekly_tip.mcfunction" (
echo tellraw @a {"text":"[Dica] Use a Bussola Regional para seguir a proxima regiao.","color":"aqua"}
)

rem ===== Shaderpacks: leia-me
> "%OVR%\shaderpacks\LEIA-ME.txt" (
echo Coloque aqui o .zip do Complementary Reimagined LITE (opcional).
)

rem ===== Verificador de mods =====
set "TOOLS=%OVR%\tools"
> "%TOOLS%\check_mods.py" (
echo import os,sys
echo mods_dir = sys.argv[1] if len(sys.argv)>1 else os.path.expanduser('~/.minecraft/mods')
echo present = [f.lower() for f in os.listdir(mods_dir)] if os.path.isdir(mods_dir) else []
echo required = ["pixelmon","jei","rubidium","oculus","ferritecore","terralith","yungsbetterdungeons","repurposed_structures","travelersbackpack","jade","inventoryprofilesnext","entityculling","ftbquests","ftblibrary"]
echo missing = [m for m in required if not any(m in f for f in present)]
echo print("Pasta de mods:", mods_dir)
echo if missing:
echo ^    print("\nFALTANDO (%d):" % len(missing))
echo ^    [print(" -", m) for m in missing]
echo ^    raise SystemExit(1)
echo else:
echo ^    print("\nTudo certo! Todos os mods essenciais foram encontrados.")
)
set "WRAPBAT=%OVR%\check_mods.bat"
> "%WRAPBAT%" (
echo @echo off
echo setlocal
echo set MODS_DIR=%%APPDATA%%\.minecraft\mods
echo python "%%~dp0tools\check_mods.py" "%%MODS_DIR%%"
echo if %%%%ERRORLEVEL%%%% NEQ 0 ( echo. ^& echo Alguns mods essenciais estao faltando. ^& pause ) else ( echo. ^& echo Tudo certo! Pode iniciar o jogo. ^& pause )
)

echo.
if "%MODE%"=="2" (
  echo Tentando gerar ZIP com utilitario nativo do Windows...
  where tar >nul 2>&1
  if not errorlevel 1 (
    tar -a -c -f "%OUTZIP%" -C "%BASE%" .
    echo ZIP criado: "%OUTZIP%"
  ) else (
    echo Nao foi possivel criar ZIP automaticamente (tar nao encontrado).
    echo A pasta pronta esta em: "%BASE%"
  )
  echo Concluido.
) else (
  echo Instalacao concluida em: "%TARGET%"
)

echo.
echo Pronto! Entre no jogo (Forge 1.20.1), crie um mundo novo e rode:
echo   /function pokefrontiers:hub
echo Para verificar mods: abra "%WRAPBAT%"
echo.
pause
exit /b
