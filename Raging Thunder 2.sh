#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

export PORT_32BIT="Y"

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR=/$directory/ports/ragingthunder2
cd $GAMEDIR

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

export LD_LIBRARY_PATH="$GAMEDIR/libs.armhf:$LD_LIBRARY_PATH"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

APK_FILE=$(ls "$GAMEDIR"/*.apk 2>/dev/null | head -n 1)
if [ -z "$APK_FILE" ]; then
  pm_message "Missing APK! Place your 32-bit Android APK in $GAMEDIR"
  sleep 5
  pm_finish
  exit 1
fi

mkdir -p "$GAMEDIR/libs.armhf" "$GAMEDIR/gamedata"
if [ ! -f "$GAMEDIR/libs.armhf/librthunder2play.so" ] && [ ! -f "$GAMEDIR/libs.armhf/libpolarbit.so" ]; then
  unzip -j -o "$APK_FILE" "lib/armeabi-v7a/*" "lib/armeabi/*" -d "$GAMEDIR/libs.armhf/" 2>/dev/null
fi

$GPTOKEYB "ragingthunder2" -c "$GAMEDIR/ragingthunder2.gptk" &
pm_platform_helper "$GAMEDIR/ragingthunder2"
./ragingthunder2 "$APK_FILE"

pm_finish
