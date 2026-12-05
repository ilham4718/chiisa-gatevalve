# encoding: UTF-8
# Paket .rbz (zip) untuk Chiisa Gate Valve.
import os, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.dirname(HERE)
DST = os.path.join(os.path.dirname(SRC), 'chiisa_gatevalve_v0.1.1.rbz')

FILES = ['chiisa_gatevalve.rb',
         'chiisa_gatevalve/main.rb', 'chiisa_gatevalve/data.rb',
         'chiisa_gatevalve/plate_data.rb', 'chiisa_gatevalve/geom.rb',
         'chiisa_gatevalve/builder.rb', 'chiisa_gatevalve/dialog.rb',
         'chiisa_gatevalve/icons/gatevalve24.png',
         'chiisa_gatevalve/icons/gatevalve32.png',
         'chiisa_gatevalve/README.txt']

with zipfile.ZipFile(DST, 'w', zipfile.ZIP_DEFLATED) as z:
    for rel in FILES:
        z.write(os.path.join(SRC, rel.replace('/', os.sep)), rel)

print(DST, round(os.path.getsize(DST) / 1024.0, 1), 'KB')
with zipfile.ZipFile(DST) as z:
    for n in z.namelist():
        print('  ', n, z.getinfo(n).file_size)
