#!/bin/sh
pkill -x QuickOCR || true
rm -rf /Applications/QuickOCR.app
echo "Removed. Also delete any QuickOCR entries in Login Items and Screen Recording settings."
