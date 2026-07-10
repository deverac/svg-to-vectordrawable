// Bundles the dependencies for the 'svg-to-vd.js' app into a single 'svg2vd.js' file.
const path = require('path');

module.exports = {
    entry: './svg-to-vd.js',
    target: 'node',
    output: {
        filename: 'svg2vd.js',
        path: path.resolve('..', 'svg2vd')
    }
}
