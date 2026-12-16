# Validator rules

Non-negotiable structural rules for Cribl packs. The shared
[`cribl-pack-test.yml`](https://github.com/jpe-cribl/.github/blob/v0/.github/workflows/cribl-pack-test.yml)
workflow validates pack structure and runs the shared test harness. Remaining
items are conventions to follow.

| Rule | What it means | Enforced by |
| --- | --- | --- |
| Pack ID format | IDs are lowercase and hyphenated. | Convention |
| Pack ID prefix | The prefix is one lowercase segment: `visicore-`, `cc-`, or a third-party organization's single-word name. | Convention |
| Pack ID suffix | Names end with `-io` when a pack ships Sources or Destinations. | Convention |
| No pipeline named `main` | All pipelines must have descriptive names | Shared test harness |
| Non-default routes target the group | Every non-default route sets `targetContext: group` and `output: __group` | Shared test harness |
| Final default route | One last route with `id: default`, filter `true`, pipeline `passthru` or `devnull`, and `final: true`. | Shared test harness |
| All sources have `metadata.datatype` | So route filters can match | Convention; verify locally |
| Filters must be dynamic | Never literal `false` / `0` | Shared test harness |
| Source paths | Source paths may use literal OS defaults or pack variables with defaults; environment variables are not required. | Code review |
| No hardcoded credentials | Use Cribl secrets | Code review |
| PII fields masked | `email`, `username`, `*_id`, `src_ip`, etc. before destinations | Code review |

## Running the deep validator locally

```sh
make build      # produces <pack-name>-<version>.crbl
```

Run the deep structural validator of your choice against the `.crbl` file. `make validate` builds the pack and prints a reminder to run it.
