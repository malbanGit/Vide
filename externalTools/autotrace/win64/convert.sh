#!/bin/bash
#
# Script to convert a mp4 file into a raw audio file and a bunch of vector files
# Needs mplayer, imagemagick, potrace and sox
#
mp4="TANK.mp4"
declare "HERE_$1=$(pwd)"
#export MAGICK_HOME="$(pwd)/ImageMagick"
#export PATH="$MAGICK_HOME/bin:$PATH"
#export DYLD_LIBRARY_PATH="$MAGICK_HOME/lib/"

if [ "$1" = "clean" ]; then
	rm -rf png pnm vec
fi

if [ ! -e png ] || [ ! -e audiodump.wav ]; then
	mkdir png
	cd png
	../mplayer/mplayer -autosync 30 -ao pcm:fast -vo png "../$mp4" -benchmark
	mv audiodump.wav ..
	cd ..
fi

if [ ! -e pnm ]; then
	mkdir pnm
	cd png
	for x in *; do
		echo "Converting $x.."
#		convert $x ../pnm/${x%.png}.pnm;
#		convert -threshold 45000 +dither -despeckle -despeckle -despeckle -monochrome -despeckle -despeckle -despeckle -resize 200%  $x ../pnm/${x%.png}.pnm;
# -threshold 30000, "difference" between black and white
# la linea has a pretty "bright" background -> 30000
# blabla has a darker background -> 45000
		convert +dither -resize 480x360\! -despeckle -despeckle -despeckle -monochrome -despeckle -despeckle -despeckle  $x ../pnm/${x%.png}.pnm
	done
	cd ..
fi

#if [ ! -e vec ]; then
#	mkdir vec
#	cd pnm
#	for x in *; do
#		echo "Converting to jason $x.."
#		../potrace/potrace -a 0  -O 1 -b geojson -o ../vec/${x%.pnm}.vec $x
#	done
#	cd ..
#fi

if [ ! -e svg ]; then
	mkdir svg
	cd pnm
	for x in *; do
		echo "Converting to svg $x.."
# -error-threshold=0.2 into how many single vectors curves are "splitted", the higher (0.5, 1, 2,3,4...) the blockier
# -line-reversion-threshold=1000 -line-threshold=1000 ensures now "curves" are built
# -background-color=000000 if background is black than lines are correct found

		../autotrace/autotrace -error-threshold=0.2 -background-color=000000 -centerline -line-reversion-threshold=1000 -line-threshold=1000 -output-format=svg $x >../svg/${x%.pnm}.svg
	done
	cd ..
fi

#Audio:
#Vectrex: 390 samples per 2 Vblanks, 60Hz VBlank
#390*(60/2)=11700 Hz sample rate
if [ ! -e audiodump.raw ]; then
#	sox/sox audiodump.wav -t raw -e signed-integer -b 8 -c 1 -r 11700 audiodump.raw gain -1
	sox/sox audiodump.wav -t raw -e signed-integer -b 8 -c 1 -r 11700 audiodump.raw gain -1
fi

./combine.php >vec.bin
