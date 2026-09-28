if [ "$#" -ne 1 ]; then
    echo "Usage: fun-house-scan FILE_STEM" >&2
    exit 2
fi

filename="${1}.png"

scanhq "$@"

echo "Rotating and cropping $filename"

magick mogrify -crop 5100x6600+0+0 -rotate 90 "$filename"
