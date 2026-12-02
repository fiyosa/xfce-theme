sudo apt install xfce4-genmon-plugin intel-gpu-tools

sudo setcap cap_perfmon+ep "$(which intel_gpu_top)"

mkdir -p ~/.config/xfce4/scripts

mv ./net-monitor.sh ./system-monitor.sh ./temp-monitor.sh ./workspace-monitor.sh ~/.config/xfce4/scripts/

chmod +x ~/.config/xfce4/scripts/*.sh

# manual setup GUI
- right click on panel, select 'Panel Preferences...', select 'Items, then select 'Add'
- select 'Generic Monitor', then click Add. close
- right click on plugin, select Properties
- fill Command with home/NAMA_USER/.config/xfce4/scripts/system-monitor.sh
- remove flag on Label
- fill Period with :
--> net-monitor.sh = 1
--> system-monitor.sh = 2.5
--> temp-monitor.sh = 3
--> workspace-monitor.sh = 0.25