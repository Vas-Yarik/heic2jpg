#!/bin/bash
if [[ $# -eq 0 ]]; then
    echo "Usage: $0 DIRECTORY [-a]"
    exit 1
fi

DIRECTORY="$1"
if [[ ! -d "$DIRECTORY" ]]; then
    echo "Error: Directory '$DIRECTORY' does not exist."
    exit 1
fi

OUTDIR="${DIRECTORY%/*}/out"
if [ -d "$OUTDIR" ]; then
    echo "Folder '$OUTDIR' already exists."
else
    mkdir "$OUTDIR"
    if [ $? -eq 0 ]; then
        echo "Successfully created folder '$OUTDIR'"
    else
        echo "Failed to create folder '$OUTDIR'"
        exit 1
    fi
fi

ERROR_LOG="error.log"
if [ -f "${OUTDIR}/${ERROR_LOG}" ]; then
    echo "Error log ${OUTDIR}/${ERROR_LOG} already exists."
else
    touch ${OUTDIR}/${ERROR_LOG}
    if [ $? -eq 0 ]; then
        echo "Successfully created error log ${OUTDIR}/${ERROR_LOG}"
    else
        echo "Failed to create error log ${OUTDIR}/${ERROR_LOG}"
        exit 1
    fi
fi

handle_result() {
    if [ $? -eq 0 ]; then
        echo -n "OK"
    else
        echo -n "FAIL"
        TIME_STAMP=$(date "+%Y-%m-%d %H:%M:%S")
        echo -n "${TIME_STAMP} $1 failed with error: " >> "${OUTDIR}/${ERROR_LOG}"
        cat "convert.err" >> "${OUTDIR}/${ERROR_LOG}"
        rm "convert.err"
    fi
}

echo ====================== HEIC to JPEG ======================
echo Directory to search: ${DIRECTORY}
echo Directory to result: ${OUTDIR}
echo Error log: ${OUTDIR}/${ERROR_LOG}
echo ---

find "$DIRECTORY" -type f -iname "*.HEIC" | while read FILEPATH; do
    DIRNAME=$(dirname "$FILEPATH")
    BASENAME=$(basename "$FILEPATH")
    ONLYNAME=${BASENAME%.*}
    echo -en "\t> Converting ${DIRNAME}/${BASENAME}... "
    {
        convertFlags=""
        if [[ $2 == "-a" ]]; then 
            convertFlags="--with-xmp --with-exif "
        fi
        heif-convert ${DIRNAME}/${BASENAME} -o ${OUTDIR}/${ONLYNAME}.jpg -q 100 --quiet ${convertFlags}
    } 2>convert.err
    handle_result "Converting ${DIRNAME}/${BASENAME}"
    echo -n " "

    TEMP_OUT="${OUTDIR}/${ONLYNAME}"
    {
        CREATE_DATE=$(exiftool -s -s -s  -DateTimeOriginal ${DIRNAME}/${BASENAME} | sed 's/ /_/g')
        if [[ -z ${CREATE_DATE} ]]; then
            echo -n "BAD_EXIF " 
        fi
        mv ${TEMP_OUT}.jpg ${OUTDIR}/${CREATE_DATE}__${ONLYNAME}.jpg
    } 2>convert.err
    handle_result "Renaming ${TEMP_OUT}.jpg"
    echo -n " "

    # {
    #     rm ${TEMP_OUT}.xmp
    # } 2>convert.err
    # handle_result "Deleting temp file ${TEMP_OUT}.xmp"
    # echo -n " "
    echo "Result: DATE_${TEMP_OUT}.jpg"
done