# Validator rules

Non-negotiable structural rules for Cribl packs.
The CI `validate` job runs the shared `scripts/validate-pack-structure.sh` from
`jpe-cribl/.github/scripts/` (checked out to `.gh-shared/` in CI) to enforce the
machine-checkable subset; the rest are conventions to follow.

| Rule | What it means | Enforced by |
| --- | --- | --- |
| Pack ID format | IDs are lowercase and hyphenated. | Convention |
| Pack ID prefix | The prefix is one lowercase segment: `visicore-`, `cc-`, or a third-party organization's single-word name. | Convention |
| Pack ID suffix | Names end with `-io` when a pack ships Sources or Destinations. | Convention |
| No pipeline named `main` | All pipelines must have descriptive names | `routes.test.ts` |
| Non-default routes target the group | Every non-default route sets `targetContext: group` and `output: __group` | `routes.test.ts` |
| Final default route | Exactly one per pack, and last: `id: default`, `filter: "true"`, `pipeline: passthru` or `devnull`, `final: true`. | `routes.test.ts` |
| All sources have `metadata.datatype` | So route filters can match | Convention; verify locally |
| Filters must be dynamic | Never literal `false` / `0` | `routes.test.ts` |
| Source paths | Source paths may use literal OS defaults or pack variables with defaults; environment variables are not required. | Code review |
| No hardcoded credentials | Use Cribl secrets | Code review |
| PII fields masked | `email`, `username`, `*_id`, `src_ip`, etc. before destinations | Code review |

## Running the deep validator locally

```sh
make build      # produces <pack-name>-<version>.crbl
```

Run the deep structural validator of your choice against the `.crbl` file.
`make validate` builds the pack and prints a reminder to run it.
