if [ "$#" -ne 1 ]; then
    echo "Usage: scanhq FILE_STEM" >&2
    exit 2
fi

filename="${1}.png"

shouldcontinue=$(scanimage --format=png | imv -c "bind <Return> exec printf yes; quit" -)

if [ -z "$shouldcontinue" ]; then
    exit 3
elif [ "$shouldcontinue" != "yes" ]; then
    echo "Something unexpected occurred: $shouldcontinue" >&2
    exit 1
fi

echo "Scanning to $filename"

scanimage --format=png --resolution=600 --compression=None -o "$filename"

rgbvalues=$(magick "$filename" -crop 4900x300+100+6700 -scale 1x1! -format "%[fx:100*r]%%,%[fx:100*g]%%,%[fx:100*b]%%" info:)

redvalue=$(echo "$rgbvalues" | cut -d, -f1)
greenvalue=$(echo "$rgbvalues" | cut -d, -f2)
bluevalue=$(echo "$rgbvalues" | cut -d, -f3)

echo "Adjusting white point to $rgbvalues"

magick mogrify -channel R -level 0%,"$redvalue" \
               -channel G -level 0%,"$greenvalue" \
               -channel B -level 0%,"$bluevalue" +channel "$filename"
