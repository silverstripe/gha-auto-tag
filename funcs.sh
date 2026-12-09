# Auto-tag support logic used by action.yml - sourced rather than executed
# Requires php

# Prints the major of a branch e.g. 1.16, or refs/heads/1.16, otherwise prints an empty line
# $1 - github ref e.g. refs/heads/1.16
major_branch() {
    local GITHUB_REF=$1
    local MAJOR_BRANCH
    # Try and determine the major branch from the github ref e.g. 1.16, or refs/heads/1.16
    MAJOR_BRANCH=""
    if [[ $GITHUB_REF =~ ^([0-9]+)\.[0-9]+$ ]]; then
      MAJOR_BRANCH="${BASH_REMATCH[1]}"
    elif [[ $GITHUB_REF =~ ^refs/heads/([0-9]+)\.[0-9]+$ ]]; then
      MAJOR_BRANCH="${BASH_REMATCH[1]}"
    fi
    echo "$MAJOR_BRANCH"
}

# Prints the highest semver tag in the given major, otherwise prints an empty line
# Reads the JSON array of tags from the GitHub API in __tags.json in the current directory
# $1 - regex for the major version e.g. 1 or [0-9]+
highest_tag() {
    local MAJOR_RX=$1
    # Get highest semver tag from list
    MAJOR_RX="$MAJOR_RX" php -r '
        $major_rx = getenv("MAJOR_RX");
        $json = json_decode(file_get_contents("__tags.json"), true);
        $tags = [];
        foreach ($json as $record) {
            if (preg_match("#^{$major_rx}\.[0-9]+\.[0-9]+$#", $record["name"])) {
                $tags[] = $record["name"];
            }
        }
        usort($tags, "version_compare");
        echo $tags[count($tags) - 1] ?? "";
    '
}

# Prints the name of the tag that other actions use e.g. v1, or v0.1 for a 0.x release
# $1 - major version of the tag
# $2 - minor version of the tag
new_tag() {
    local MAJOR=$1
    local MINOR=$2
    local NEW_TAG
    NEW_TAG="v${MAJOR}"
    if [ "$MAJOR" == "0" ]; then
      NEW_TAG=("v${MAJOR}.${MINOR}")
    fi
    echo "$NEW_TAG"
}
