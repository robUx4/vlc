#!/bin/sh

# OUTPUT file name is the first argument
# or defaults to vlc_about.h
OUTPUT=${1:-vlc_about.h}

(echo "/* Automatically generated file - DO NOT EDIT */" && \
	echo "static const char psz_license[] =" && \
	sed 's/"/\\"/g;s/^.*$/\"&\\n\"/' "COPYING" && \
	echo ";" && \
	echo "static const char psz_thanks[] =" && \
	sed '/\$Id:/d;s/"/\\"/g;s/<.*.> //;s/^.*$/\"&\\n\"/' \
		"THANKS" && \
	echo ";" && \
	echo "static const char psz_authors[] =" && \
	sed '/\$Id:/d;s/"/\\"/g;s/<.*.> //;s/^.*$/\"&\\n\"/' \
		"AUTHORS" && \
	echo ";") >> "$OUTPUT"