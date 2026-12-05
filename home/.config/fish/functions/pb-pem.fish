# Copy a PEM file to the clipboard as one line, with each newline written as a
# literal \n, for use as an environment variable.
function pb-pem --argument-names file --description "Copy a PEM file as one line"
    echo (string join '\n' <$file)'\n' | pbcopy
end
