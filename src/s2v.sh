#!/bin/sh
set -e

# Get absolute path.
CUR_DIR=`pwd`
SCRIPT_DIR=`dirname $0`
cd $SCRIPT_DIR
cd ..
ABS_PATH=`pwd`
cd $CUR_DIR


case "$1" in
    '-0')
        shift
        $0 -1 $*
        $0 -2 $*
        $0 -3 $*
        ;;

    '-1')
        node $ABS_PATH/svg2vd/svg2vd.js -i=$2  -o=$2.1.xml
        echo "Wrote $2.1.xml"
        ;;
    '--1')
        shift
        node $ABS_PATH/svg2vd/svg2vd.js $*
        ;;


    '-2')
        java -jar $ABS_PATH/svg2vector/svg2vector-1.0.3.jar --file $2 --output $2.2.xml
        ;;
    '--2')
        shift
        java -jar $ABS_PATH/svg2vector/svg2vector-1.0.3.jar $*
        ;;


    '-3')
        # Input filename must be preceded by './'.
        # Output filename has '.svg' auto-replaced with '.xml'.
        # Unsupported elements: 'text', 'tspan'.
        # Scaling of the stroke width is ignored.
        $ABS_PATH/vd-tool/bin/vd-tool -c -in ./$2
        TMP_XML=${2%.*}.xml
        mv $TMP_XML $2.3.xml
        echo "Wrote $2.3.xml"
        ;;
    '--3')
        shift
        $ABS_PATH/vd-tool/bin/vd-tool $*
        ;;

    '-v' | '--view')
        $ABS_PATH/vd-tool/bin/vd-tool -d -in $2
        ;;
    '-h' | '--help')
        EXE=`basename $0`

        echo "Convert an SVG file to Android's VectorDrawable format using three different"
        echo "tools. Use the '--#' param to pass arbitrary parameters to a specific tool."
        echo ""
        echo "Usage:"
        echo "  $EXE  file.svg              Convert file using -2."
        echo ""
        echo "  $EXE  -0 file.svg           Convert file.svg using -1, -2, and -3."
        echo "  $EXE  -1 file.svg           Convert file.svg using svg2vd."
        echo "  $EXE  -2 file.svg           Convert file.svg using svg2vector."
        echo "  $EXE  -3 file.svg           Convert file.svg using vd-tool."
        echo ""
        echo "  $EXE --1 ARGS               Run svg2vd with ARGS. (Node.js)"
        echo "  $EXE --2 ARGS               Run svg2vector with ARGS. (Java)"
        echo "  $EXE --3 ARGS               Run vd-tool with ARGS. (Java)"
        echo ""
        echo "  $EXE -v | --view file.xml   Display VectorDrawable XML file."
        echo "  $EXE -h | --help            Show this help."
        echo ""
        echo "Examples:"
        echo "   $EXE --3 --help            Show help for tool 3 (vd-tool)."
        echo "   $EXE -1 app.svg            Generate app.svg.1.xml."
        echo "   $EXE -v app.svg.1.xml      Display XML file."
        ;;
     *)
        # Convert SVG file using tool 2.
        $ABS_PATH/src/s2v.sh -2 $1
        ;;
esac
