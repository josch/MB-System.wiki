![PatchSurveyEM122](https://mister-muffin.de/p/K2OP.png)

```
sudo port install wget
wget https://raw.githubusercontent.com/wiki/josch/MB-System/data.tar.xz
tar xf data.tar.xz
cd data
~/git/CHRT/build/bin/convert_soundings *.txt
for i in $(seq 0 13); do printf "%05d.bin\n" "$i"; done > PatchSurveyEM122.lst
wget https://raw.githubusercontent.com/wiki/josch/MB-System/clientserver.xml
~/git/CHRT/build/bin/SGEngine_Server clientserver.xml
wget https://raw.githubusercontent.com/wiki/josch/MB-System/PatchSurveyEM122.cmd
~/git/CHRT/build/bin/SGEngine_Client clientserver.xml < PatchSurveyEM122.cmd
```