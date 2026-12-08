# Merge 와 restack 안전

이 문서는 [Shipping](../playbooks/shipping.md) 과 함께, 그리고 [Autopilot-stack](../playbooks/autopilot-stack.md) 에서 토폴로지를 바꾸기 전에 쓴다. CI 와 blocker 분류는 기존 watcher 가 계속 맡는다. 이 작업들은 revision 과 목적지 검사를 더할 뿐, merge 권한을 주지 않는다.

## 대기 중인 두 메커니즘을 모두 읽는다

설치된 플러그인의 `skills/zzzinho-mode/scripts/watch-pr/` 디렉토리 아래 `ship-pr` 을 쓴다. GitHub 통신, 파싱, 취소 순서, 재확인은 이 명령이 맡는다. watcher 와 이 명령은 저장소, PR 번호, head OID, base branch, base OID 를 담은 `LandingRevision` 하나를 공유한다.

```sh
ship-pr inspect --repo "$owner/$repo" --pr "$pr" > "$record_file"
ship-pr cancel-pending --record "$record_file"
```

설치된 명령이 PATH 에 없으면 전체 경로로 실행한다. inspect 는 대기 중인 두 메커니즘과, 있으면 merge commit 까지 담은 파싱된 landing 기록과 함께 `kind: inspected` 를 낸다. 그 기록을 검증 근거와 함께 저장한다. 취소는 저장된 기록을 받아 현재 상태를 다시 읽고, auto-merge 가 있으면 끄고, queue 소속을 다시 읽어 필요하면 queue 에서 빼고, 같은 열린 landing revision 에서 두 메커니즘이 모두 없음을 검증한다. merge, push, retarget 을 하지 않고 landing 권한도 주지 않는다.

계획한 토폴로지 작업은 종료 코드 0 과 `kind: cancelled` 일 때만 허용된다. `changed`, `not-open`, `still-pending` 은 관찰한 기록과 함께 종료 코드 1 을 낸다. `unavailable` 은 읽기나 변경 실패와 함께 종료 코드 1 을 낸다. 필드가 없거나 API 가 지원되지 않는 것은 요청이 없다는 뜻이 아니다. 다시 쓰기 전에 이 결과들을 정리한다. 불일치를 피하려고 저장된 기록을 갈아끼우지 않는다.

영향받는 의존 체인을 확정하고, 이 작업이 다시 쓰는 각 branch 의 주인과 먼저 조율한다. 맥락이 바뀌는 하위 PR 을 포함해 영향받는 PR 마다 inspect 하고 취소한다. 관련 없는 PR 은 건드리지 않는다. 취소는 관찰된 상태일 뿐, 다른 주체가 이후에 다시 거는 것을 막는 잠금이 아니다. 상태가 바뀌면 멈추고 정리한다. Origin 은 설치된 서비스를 통해 같은 수준으로 검증된 작업을 제공해야 한다. 이 명령은 GitHub 전용이므로 Origin 지원이라고 내세우지 않는다.

## 동시 쓰기와 하위 변경을 보존한다

다시 쓰기 전에 `git ls-remote --exit-code origin "refs/heads/$branch"` 로 원격 branch SHA 를 잡고, 정확히 의도한 ref 만 돌아왔는지 검증한다. 그 SHA 를 작업 기록에 남긴다. 암묵적 lease 나 이전에 읽은 값만으로는 부족하다. 백그라운드 fetch 가 tracking ref 를 옮길 수 있다.

상위 squash 가 의도한 목적지에 들어갔음을 확인한 뒤 trunk 를 fetch 하고, 이 하위 branch 가 기반으로 삼았던 기록된 옛 상위 tip 을 찾는다. 그것이 하위 branch 의 조상인지 검증하고 `old-parent..child` 를 살펴 그 범위에 하위 작업만 있는지 확인한다. 아니면 진행하기 전에 경계를 다시 세운다. 상위의 새 squash commit 에서 경계를 추론하지 않는다.

```sh
git merge-base --is-ancestor "$old_parent_tip" "$child"
git rebase --onto "$trunk_tip" "$old_parent_tip" "$child"
git push --force-with-lease="refs/heads/$child:$captured_remote_head" \
  origin "HEAD:refs/heads/$child"
```

rebase 는 하위 branch 의 깨끗한 worktree, 곧 `HEAD` 가 준비된 하위 branch 인 곳에서 실행한다. 그래야 상위의 옛 commit 이 빠진다. 결과 diff 와 내용을 살피고, 리뷰가 여전히 유효한지 다시 판단하고, 새 head 에서 검사를 돌린다. lease 가 push 를 거부하면 fetch 해서 동시 작업을 정리한다. lease 를 갱신해 덮어쓰기를 무작정 다시 시도하지 않는다. retarget 은 취소가 검증된 뒤에만 한다. 이후 단계를 준비할 때 남은 하위 branch 마다 기록된 경계를 보관한다.

## 서비스가 지켜주는 것

GitHub 의 즉시 merge head 조건은 `gh` 의 `--match-head-commit`, GraphQL `mergePullRequest` 의 `expectedHeadOid`, REST merge endpoint 의 `sha` 다. 이 중 하나를 쓰고, 검증한 정확한 SHA 를 넣는다. 어느 것도 기대하는 base branch 조건은 주지 않는다. 직전과 직후에 base 를 관찰하고 retarget 을 조율한다. 그 관찰을 원자적이라고 부르지 않는다.

queue 나 자동 요청은 그것이 받아들여진 revision 보다 오래 남을 수 있다. 저장소의 기존 규칙이 최종 revision 과 merge 맥락에 필요한 검증을 강제할 때만 쓴다. 산문으로 된 판정이나 옛 head 의 초록 체크는 그런 게이트가 아니다. 그 보장을 확인할 수 없으면 즉시 실행하는 보호된 merge 를 위해 계속 지켜본다. 저장소가 queue 를 요구하면 보호를 우회하지 말고 그 충족되지 않은 게이트에서 멈춘다.

merge 뒤에는 상태 `MERGED`, 승인된 최종 head, 의도한 base, null 이 아닌 merge commit 을 확인한다. 목적지를 fetch 하고 `git merge-base --is-ancestor "$merge_commit" "$destination_tip"` 를 실행한 다음, 넘어가기 전에 결과 내용을 확인한다. 서비스가 관련 사실을 알려주지 못하면 결과는 확인되지 않은 상태로 남는다.

서비스 참고 자료: [GitHub CLI merge 플래그](https://cli.github.com/manual/gh_pr_merge), [GraphQL pull request 와 queue mutation](https://docs.github.com/en/graphql/reference/pulls), [REST merge endpoint](https://docs.github.com/en/rest/pulls/pulls#merge-a-pull-request). 설치된 서비스의 기능이 이와 다르면 다시 확인한다. 서비스 동작은 운영 PR 이 아니라 버려도 되는 저장소에서 시험한다.
