bats_require_minimum_version 1.7.0

setup() {
    # GitHub Actions runs bash steps with -o pipefail
    set -o pipefail
    source "$BATS_TEST_DIRNAME/../funcs.sh"
    # highest_tag reads __tags.json from the working directory
    cd "$BATS_TEST_TMPDIR"
}

# major_branch

@test "major_branch gives the major of a bare minor branch name" {
    run major_branch 1.16
    [ "$status" -eq 0 ]
    [ "$output" = "1" ]
}

@test "major_branch gives the major of a refs/heads minor branch" {
    run major_branch refs/heads/10.2
    [ "$status" -eq 0 ]
    [ "$output" = "10" ]
}

@test "major_branch is empty for a non-numeric branch" {
    run major_branch refs/heads/main
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
}

@test "major_branch is empty for a major-only branch" {
    run major_branch refs/heads/1
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
}

@test "major_branch is empty for a tag ref" {
    run major_branch refs/tags/1.2.3
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
}

# highest_tag

@test "highest_tag returns the highest stable semver tag for any major" {
    echo '[{"name":"1.9.0"},{"name":"1.10.0"},{"name":"1.2.3"},{"name":"2.0.0-beta1"},{"name":"v3.0.0"}]' > __tags.json
    run highest_tag '[0-9]+'
    [ "$status" -eq 0 ]
    [ "$output" = "1.10.0" ]
}

@test "highest_tag only matches tags in the given major" {
    echo '[{"name":"1.9.0"},{"name":"2.0.0"},{"name":"1.10.1"},{"name":"11.0.0"}]' > __tags.json
    run highest_tag 1
    [ "$status" -eq 0 ]
    [ "$output" = "1.10.1" ]
}

@test "highest_tag is empty when no tag is in the major" {
    echo '[{"name":"1.9.0"},{"name":"2.0.0"}]' > __tags.json
    run highest_tag 3
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
}

@test "highest_tag is empty for an empty tag list" {
    echo '[]' > __tags.json
    run highest_tag '[0-9]+'
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
}

# new_tag

@test "new_tag gives v<major> for a major above 0" {
    run new_tag 1 16
    [ "$status" -eq 0 ]
    [ "$output" = "v1" ]
}

@test "new_tag gives v0.<minor> for major 0" {
    run new_tag 0 1
    [ "$status" -eq 0 ]
    [ "$output" = "v0.1" ]
}

@test "new_tag does not treat a multi-digit major ending in 0 as major 0" {
    run new_tag 10 0
    [ "$status" -eq 0 ]
    [ "$output" = "v10" ]
}
