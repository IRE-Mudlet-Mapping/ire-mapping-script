#!/usr/bin/env python3
"""Run area cache regressions against embedded mapper Lua, its scripts' event handlers as Mudlet registers them."""
import os
from pathlib import Path
import subprocess
import tempfile
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
package = ET.parse(root / 'mudlet-mapper.xml').getroot()
scripts = {node.findtext('name'): node for node in package.iter('Script')}
code = '\n'.join(node.text or '' for node in package.iter('script'))
# Load complete functions from the package, preserving their actual control flow.
def function(start, end):
    return code[code.index(start):code.index(end, code.index(start))]

with tempfile.TemporaryDirectory() as directory:
    source = Path(directory) / 'area-functions.lua'
    chunks = [function('function mmp.gotoAreaID(', 'function mmp.gotoFeature(')]
    handlers = []
    # Mudlet calls the function a script is named after for each event its eventHandlerList names
    for name in ('mmp.regenerateAreas', 'mmp.mapdata_changed'):
        chunks.append(scripts[name].findtext('script'))
        for event in scripts[name].findall('eventHandlerList/string'):
            handlers.append('{%r, %r}' % (event.text, name))
    source.write_text('testHandlers = {' + ', '.join(handlers) + '}\n' + '\n'.join(chunks))
    subprocess.run([os.environ.get('LUA', 'lua'), str(root / 'tests/area-cache.lua'), str(source)], check=True)
