#!/bin/sh

filename="$1".png

shouldcontinue=$(scanimage --format=png | imv -c "bind <Return> exec printf yes; quit" -)

if [ -z "$shouldcontinue" ]; then
	exit 0
elif [ "$shouldcontinue" != "yes" ]; then
	echo "Something unexpected occurred: $shouldcontinue"
	exit 1
fi

echo "Scanning to $filename"

scanimage --format=png --resolution=600 --compression=None -o "$filename"

rgbvalues=$(magick "$filename" -crop 4900x300+100+6700 -scale 1x1! -format "%[fx:100*r]%%,%[fx:100*g]%%,%[fx:100*b]%%" info:)

redvalue=$(echo "$rgbvalues" | cut -d, -f1)
greenvalue=$(echo "$rgbvalues" | cut -d, -f2)
bluevalue=$(echo "$rgbvalues" | cut -d, -f3)

echo "Rotating, cropping, and adjusting white point to $rgbvalues"

magick mogrify -channel R -level 0%,"$redvalue"\
               -channel G -level 0%,"$greenvalue"\
               -channel B -level 0%,"$bluevalue" +channel\
               -crop 5100x6600+0+0 -rotate 90 "$filename"
