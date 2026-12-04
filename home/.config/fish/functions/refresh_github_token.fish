function refresh_github_token --description "Export GITHUB_TOKEN from the gh keyring"
    if not command -q gh
        echo "refresh_github_token: gh is not installed" >&2
        return 1
    end

    # `env -u` strips GH_TOKEN/GITHUB_TOKEN before calling gh. Tools like the
    # Copilot app inject their own narrowly-scoped token into the environment,
    # and `gh auth token` echoes that back when it's set. Unsetting it forces gh
    # to return the keyring credential, which is the one carrying read:packages.
    set -l token (env -u GH_TOKEN -u GITHUB_TOKEN gh auth token 2>/dev/null)

    if test -z "$token"
        echo "refresh_github_token: no keyring credential found" >&2
        echo "  run: gh auth login -s read:packages" >&2
        return 1
    end

    set -gx GITHUB_TOKEN $token
end
