# Claude Code cloud 세션에서 PR 읽기

Claude Code cloud 세션의 GitHub proxy 는 GraphQL 을 HTTP 403 으로 거부한다. 그러면 `ship-pr inspect` 는 `unavailable` 을 보고하고, `gh pr view`, `gh pr list`, `gh pr checks`, `gh pr ready`, `gh pr merge` 도 같은 거부로 실패한다. `watch-pr` 는 첫 거부에서 아래 REST 읽기로 바꾸고 계속 PR 상태의 출처가 된다. proxy 는 세션에 연결된 저장소에 대해 REST 를 제공한다. 아래 읽기는 그런 곳에서 watcher 가 보고하지 않는 것에만 쓰고, 다른 곳에서는 쓰지 않는다.

## REST 읽기

각 명령은 `gh` 2.89.0 으로 cloud 세션에서 실행했고, 가장 최근은 2026-11-23 이다. 단, 페이지를 넘기는 check-runs, commit status, Actions run, job, review, review comment 읽기는 cloud 세션 밖에서 실행했다. cloud 세션에서 `gh api --paginate --slurp` 는 pull request 목록의 다음 페이지 링크를 따라 9 페이지까지 갔고, 2026-11-28 에 `per_page=1` 로 PR 대화 댓글 3 페이지까지 갔다. proxy 가 모든 목록의 다음 페이지 링크를 제공하는지는 시험하지 않았다. 그러니 페이지를 넘기는 읽기가 `total_count` 를 보고하면 그만큼의 행이 돌아왔는지 확인한다.

| 사실                                | 명령                                                                                             |
| ----------------------------------- | ------------------------------------------------------------------------------------------------ |
| 상태, draft, mergeability, head     | `gh api "repos/<owner>/<repo>/pulls/<pr>"`                                                       |
| branch 의 열린 PR                   | `gh api "repos/<owner>/<repo>/pulls?head=<owner>:<branch>&state=open"`                           |
| head 의 check run                   | `gh api --paginate --slurp "repos/<owner>/<repo>/commits/<head-sha>/check-runs?per_page=100"`    |
| head 의 commit status               | `gh api --paginate --slurp "repos/<owner>/<repo>/commits/<head-sha>/status?per_page=100"`        |
| head 의 check suite                 | `gh api --paginate --slurp "repos/<owner>/<repo>/commits/<head-sha>/check-suites?per_page=100"`  |
| head 의 Actions run                 | `gh api --paginate --slurp "repos/<owner>/<repo>/actions/runs?head_sha=<head-sha>&per_page=100"` |
| Actions run 의 job 과 step          | `gh api --paginate --slurp "repos/<owner>/<repo>/actions/runs/<run-id>/jobs?per_page=100"`       |
| Actions job 하나의 로그             | `gh api "repos/<owner>/<repo>/actions/jobs/<job-id>/logs"`                                       |
| Actions run 요약                    | `gh run view <run-id>`                                                                           |
| Actions run 로그                    | `gh run view <run-id> --log`                                                                     |
| 최근 Actions run                    | `gh run list`                                                                                    |
| review                              | `gh api --paginate --slurp "repos/<owner>/<repo>/pulls/<pr>/reviews?per_page=100"`               |
| review comment                      | `gh api --paginate --slurp "repos/<owner>/<repo>/pulls/<pr>/comments?per_page=100"`              |
| 대화 댓글                           | `gh api --paginate --slurp "repos/<owner>/<repo>/issues/<pr>/comments?per_page=100"`             |
| review thread 와 resolve 여부       | `gh api "repos/<owner>/<repo>/pulls/<pr>/ccr/review_threads"`                                    |

`--paginate --slurp` 읽기는 모든 페이지를 담은 JSON 배열 하나를 출력하므로 각 페이지에서 행을 꺼낸다. `.[].check_runs[]`, `.[].statuses[]`, `.[].check_suites[]`, `.[].workflow_runs[]`, `.[].jobs[]`, 그리고 review, review comment, 대화 댓글은 `.[][]` 다. commit status 읽기는 페이지마다 모든 status 를 합친 `state`(`success`, `failure`, `pending`)를 되풀이하므로 `.[0].state` 에서 읽는다. status 가 없는 commit(`.[0].total_count` 가 0)도 `pending` 을 보고하므로 check run 만으로 판단한다. `gh` 는 `--slurp` 와 `--jq` 를 함께 쓰지 못하게 하므로 출력을 `jq` 로 pipe 한다. `--paginate` 가 없으면 목록 읽기는 첫 페이지만 돌려준다.

`head.sha`, `draft`, `mergeable`, `mergeable_state` 는 첫 명령에서 읽는다. `mergeable` 은 GitHub 가 계산하기 전까지 `null` 이므로 믿기 전에 다시 읽는다.

`gh pr checks` 는 check run 과 commit status 를 모두 나열하므로 둘 다 읽는다. check run 은 `status` 가 `completed` 가 될 때까지 대기 중이다. 그다음 `conclusion` 이 결과를 준다. `success` 는 통과, `failure`, `timed_out`, `action_required` 는 실패, `cancelled`, `skipped`, `neutral` 은 통과도 실패도 아니다. commit status 는 결과를 `state` 에 담는다: `success`, `failure` 나 `error`, 또는 `pending`. Actions check 의 `details_url` 은 `actions/runs/<run-id>/job/<job-id>` 로 끝난다. 로그가 만료되면 GitHub 는 로그 읽기에 HTTP 410 으로 답한다.

`ccr/review_threads` 는 GitHub REST API 가 아니라 cloud 세션 proxy 의 경로다. 스레드마다 `resolved`, `outdated`, `path`, `line`, `comment_ids` 를 담은 객체 하나를 돌려준다. 스레드 내용을 읽으려면 `comment_ids` 를 review comment 와 맞춘다. proxy 는 `gh api --method POST "repos/<owner>/<repo>/pulls/<pr>/ccr/ready_for_review"` 도 제공한다. `gh pr ready` 가 실패하는 곳에서 draft PR 을 ready 로 바꾸고 `{"draft":false}` 로 답한다. 2026-11-28 에 cloud 세션에서 실행했다.

## 한계

- 이 읽기들은 한 시점의 스냅샷이다. watcher 의 재확인, merge 게이트, 읽기 사이에 head 가 움직였는지 보는 검사를 대신하지 못한다. 다른 읽기 뒤에 PR 의 head 를 다시 읽고, 바뀌었으면 처음부터 다시 한다.
- `ship-pr` 과 `gh pr merge` 는 GraphQL 이 필요하므로 Shipping 과 merge 안전 작업은 cloud 세션에서 실행할 수 없다.
- 세션에 연결되지 않은 저장소는 모든 REST 읽기에 HTTP 403 으로 답한다.
