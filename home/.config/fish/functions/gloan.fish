# Clone a GitHub repo into $PROJECTS/<owner>/<repo> and cd into it.
# Inspired by https://gist.github.com/searls/62d5cb2f736a75c73ae2
#
#   gloan testdouble/testdouble.js
function gloan --argument-names nwo --description "Clone owner/repo into ~/src and cd into it"
    if not string match -qr '^[^/]+/[^/]+$' -- $nwo
        echo "Usage: gloan <owner>/<repo>" >&2
        return 1
    end
    set -l dir $PROJECTS/$nwo
    test -d $dir; or gh repo clone $nwo $dir; or return
    cd $dir
end
