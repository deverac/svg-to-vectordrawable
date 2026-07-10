// This app converts an SVG file to Android's VectorDrawable format.
//
// This file will NOT work if run from the './svg-to-vectordrawable/src' directory.
// This file MUST be run from within an installed version of svg2vectordrawable.
//
//     git clone https://github.com/Ashung/svg2vectordrawable
//     cd ./svg2vectordrawable
//     npm install
//     cp /path/to/svg-to-vd.sh ./
//     node ./svg-to-vd.sh --help

const fs = require('fs');
const { optimize } = require('svgo');
const svg2vectordrawable = require('./src/svg-to-vectordrawable');
const svgoConfig = require('./src/svgo-config');

 

function showHelp() {
    console.log("Usage:");
    console.log(" -h | --help     Show this help.")
    console.log(" -s | --strict   Abort if unrecognized tag, attribute, etc. is found.");
    console.log(" -b | --black    If 'path' has no 'fill' attribute, set to black.");
    console.log(" -x | --xmltag   Prepends '<?xml version=\"1.0\" encoding=\"utf-8\"?>'.");
    console.log(" -i=FILE_IN      Input SVG file.");
    console.log(" -o=FILE_OUT     Output VectorDrawable file. (default: FILE_IN.xml)");
    console.log(" -t=TINT         Add 'android:tint=\"TINT\" attribute. (e.g. #FF0).");
    console.log(" -f=N            Set float precision. (default: N=2)");
    console.log(" -p=A,B,...      Names of SVGO plugins to enable; 'none' to disable all.");
}


function parseArgs(ary) {
    const firstArg = 2;
    const args = {
        showHelp: false,
        filein: null,
        fileout: null,
        options: {},
        plugins: []
    };

    for (let i=firstArg; i<ary.length; i++) {
        const arg = ary[i];
        if (arg == '-h' || arg == '--help') {
            args.showHelp = true;
        } else if (arg == '-s' || arg == '--strict') {
            args.options.strict = true;
        } else if (arg == '-b' || arg == '--black') {
            args.options.fillBlack = true;
        } else if (arg == '-x' || arg == '--xmltag') {
            args.options.xmlTag = true;
        } else if (arg.startsWith('-p=')) {
            args.plugins = arg.substring('-p='.length).split(',');
        } else if (arg.startsWith('-i=')) {
            args.filein = arg.substring('-i='.length);
        } else if (arg.startsWith('-o=')) {
            args.fileout = arg.substring('-o='.length);
        } else if (arg.startsWith('-t=')) {
            args.options.tint = arg.substring('-t='.length);
        } else if (arg.startsWith('-f=')) {
            args.options.floatPrecision = parseInt(arg.substring('-f='.length)) || 2;
        }
    }
    if (args.filein && !args.fileout) {
        args.fileout = args.filein + '.xml';
    }
    return args;
}


function getSvgoConfig(floatPrec, userPlugins) {
    const svgoCfg = svgoConfig(floatPrec);
    // svg2vectordrawable ignores 'style="..."'. Enabling the 'convertStyleToAttrs'
    // plugin changes 'style="fill:red"' to 'fill="red"'.

    // Disable all SVGO plugins.
    svgoCfg.plugins.forEach(pi => {
        pi.active = false;
    });

    if (!userPlugins.length) {
        userPlugins.push('convertStyleToAttrs');
    }

    if (userPlugins[0].toLowerCase() != 'none') {
        // Enable selected plugins.
        userPlugins.forEach(upi => {
            const upiLc = upi.toLowerCase();
            svgoCfg.plugins.forEach(pi => {
                if (upiLc == pi.name.toLowerCase()) {
                    pi.active = true;
                }
            });
        });
    }

    return svgoCfg;
}


const args = parseArgs(process.argv);

if (!args.showHelp && args.filein) {
    // Both 'svgo' and 'svg2vectordrawable' manipulate the precision of float
    // numbers, so they should both be configured to agree.
    const rawSvgCode = fs.readFileSync(args.filein, 'utf-8');
    const svgoCfg = getSvgoConfig(args.options.floatPrecision, args.plugins);

    // The vd-tool viewer chokes on (e.g.) '1px', so remove 'px'.
    //const svgCode = optimize(rawSvgCode, svgoCfg).data.replace(/"(\d+)px"/g, '"$1"');
    const svgCode = optimize(rawSvgCode, svgoCfg).data.replace(/px"/g, '"');

    svg2vectordrawable(svgCode, args.options).then(xml => {
        fs.writeFileSync(args.fileout, xml);
    }).catch((e) => {
        console.error("Failed to convert "+args.filein+".", e.message);
        process.exit(1);
    });
} else {
    showHelp();
}
