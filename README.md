# svg-to-vectordrawable

`svg-to-vectordrawable` is a wrapper for three, separate command-line tools.
Each tool can convert an SVG file to Android's VectorDrawable format.
One of the tools includes a viewer for VectorDrawable XML files and is able
to display all VectorDrawable files in a directory.

[Node.js](https://nodejs.org/en) is required to run one of the tools.
[Java](https://www.java.com/en/) is required to run the other two tools.

`svg-to-vectordrawable` simplifies converting a **single** SVG file to
VectorDrawable format. Each tool supports extra parameters, such as
converting an entire directory, and can be run via `svg-to-vectordrawable`
or by running the tool directly.

[Android Studio](https://developer.android.com/studio) can also convert SVG
files to VectorDrawable format using its Vector Asset Studio, but it does not
provide a way to automate the task.


# Usage

    $ git clone https://github.com/deverac/svg-to-vectordrawable
    $ cd ./svg-to-vectordrawable
    $ ./src/s2v.sh --help
    Convert an SVG file to Android's VectorDrawable format using three different
    tools. Use the '--#' param to pass arbitrary parameters to a specific tool.

    Usage:
      s2v.sh  file.svg              Convert file using -2.

      s2v.sh  -0 file.svg           Convert file.svg using -1, -2, and -3.
      s2v.sh  -1 file.svg           Convert file.svg using svg2vd.
      s2v.sh  -2 file.svg           Convert file.svg using svg2vector.
      s2v.sh  -3 file.svg           Convert file.svg using vd-tool.

      s2v.sh --1 ARGS               Run svg2vd with ARGS. (Node.js)
      s2v.sh --2 ARGS               Run svg2vector with ARGS. (Java)
      s2v.sh --3 ARGS               Run vd-tool with ARGS. (Java)

      s2v.sh -v | --view file.xml   Display VectorDrawable XML file.
      s2v.sh -h | --help            Show this help.

    Examples:
       s2v.sh --3 --help            Show help for tool 3 (vd-tool).
       s2v.sh -1 app.svg            Generate app.svg.1.xml.
       s2v.sh -v app.svg.1.xml      Display XML file.





# Tools


### svg2vd

The first tool is `svg2vd`. It re-packages
[svg2vectordrawable](https://github.com/Ashung/svg2vectordrawable),
which is a Node.js application that uses an MIT license.

svg2vectordrawable does not understand (e.g.) `style="fill:red;"` so the
[svgo](https://svgo.dev/) `convertStyleToAttrs` plugin is used to transform
it to `fill="red"`. Any number of SVGO plugins can be enabled (using `-p=...`).

"px" units (e.g. `strokeWidth: 1px`), if they exist, are removed.

The alpha component is included in `fillColor` attributes. (e.g. '#FFAABBCC')

Gradients (linear and radial) are supported, but not well.

For points in a `path`, the maximum number of digits after the decimal point
can be set (with `-f=N`).

Simplifying the SVG as much as possible will aid in successful conversion.
For example, eliminate things like `transform="translate(dx, dy)"`. This can
be accomplished in [Inkscape](https://inkscape.org/) by first Selecting all
paths (Ctrl-A), then Grouping all paths (Ctrl-G), and then Ungrouping all
paths (Shift-Ctrl-G).

If the SVG file does not specify a `viewBox` then the `viewportWidth` and
`viewportHeight` attributes in the resulting VectorDrawable XML file may need
to be manually modified in order for the image to be visible in the XML viewer.
So, either add a `viewBox` to the SVG file, or modify `viewportWidth` and
`viewportHeight` in the XML file.




### svg2vector

The second tool is `svg2vector`. It is copied from
[svg2vector](https://github.com/eitanliu/svg2vector), which is a Java
application that is built from Android Studio source files dated
[Mar 3 2025](https://android.googlesource.com/platform/tools/base/+/refs/tags/studio-2025.3.3).
No license is specified.

Points in `path` use two digits after the decimal point.

Adds `android:autoMirror="true"` to the output XML file.

If you are not able to simplify the SVG file, this tool will probably be the
best at converting the SVG file.




### vd-tool

The third tool is `vd-tool`. It is copied from
[vd-tool](https://github.com/rharter/vd-tool) which is a Java application that
is built from Android Studio source files prior to Apr 6 2022 and uses
the Apache license.

Points in `path` use three digits after the decimal point.

Some elements are not supported. (e.g. filter, text, tspan, feGaussianBlur)

Includes a viewer for VectorDrawable XML images.








# Build

Both `svg2vector` and `vd-tool` are manually copied from their repositories.
The build script `build.sh` simply bundles svg2vectordrawable into a custom,
single-file app (`svg2vd.js`).

    ./build.sh         # Bundles svg2vectordrawable into svg2vd.js.
        OR
    ./build.sh dev     # Creates a dev environment for svg2vectordrawable.


