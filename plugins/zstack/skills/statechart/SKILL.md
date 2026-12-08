---
name: statechart
description: "TLA+ 모델을 TLC 로, Lean 4 증명을 검사하고 Mermaid 로 그린다. TLA+ 는 가장 짧은 버그 경로를, Lean 4 는 쉬운 말로 쓴 보조정리 그래프, 증명 트리, 빈틈, 실패한 단계, 네이티브 코드, 사용자 정의 공리를 보고한다. /statechart 에 쓴다."
---

# Statechart

TLA+ 시스템이 상태 사이를 어떻게 움직이는지, 또는 Lean 4 증명이 어떻게 돌아가는지를 사용자의 말로 그린다.

## 실행

`scripts/statechart` 는 Node 22.18~22.x, Node 23.6 이상, Bun 1.1.5 이상, Deno 2.0 이상으로 `scripts/statechart.ts` 를 실행한다. 네이티브 Windows 에서는 Node 22.18~22.x 나 Node 23.6 이상으로 `node --disable-warning=ExperimentalWarning <skill dir>/scripts/statechart.ts` 를 실행한다. 첫 위치 인자가 TLA+ 모드와 Lean 4 모드를 고른다. 두 모드 모두 `--out DIR` 는 새 폴더이거나 빈 폴더여야 한다.

### TLA+ 모델

저장소 밖 임시 폴더에서 TLA+ spec 과 config 를 쓰고 실행한다.

```sh
<skill dir>/scripts/statechart SPEC.tla [--config FILE] [--view FILE] [--out DIR]
```

첫 TLA+ 실행은 mise 로 TLC 와 Java 를 설치하므로 네트워크가 필요하다. `--tactics` 는 `.lean` 파일에만 적용되고 `.tla` 입력에서는 2로 종료한다.

### Lean 4 증명

Lean `v4.34.1` 로 고정된 `.lean` 파일이나, `lean-toolchain` 이 없는 독립 `.lean` 파일에 대해 실행한다.

```sh
<skill dir>/scripts/statechart FILE.lean THEOREM [--view FILE] [--tactics] [--out DIR]
```

- `THEOREM` 은 전체 선언 이름이나 `FILE.lean` 안에서 유일한 점 구분 접미사를 받는다. unsafe 선언과 정리가 아닌 정의는 2로 종료한다.
- 차트가 checkout 에 섞이지 않도록 `--out` 을 저장소 밖 임시 폴더로 지정한다. `--out` 이 없으면 출력은 `FILE.lean` 옆의 `<short-theorem>-proof` 로 간다.
- `--view FILE` 은 `lemmas.mmd` 와 `proof.mmd` 에 쉬운 말 view 모듈을 적용한다.
- `--tactics` 는 `proof.mmd` 상자 안에 Lean tactic 줄을 그대로 보여준다.
- `--config` 는 TLA+ spec 에만 적용되고 `.lean` 입력에서는 2로 종료한다.
- toolchain 은 `LEAN_SYSROOT`, 패키지 루트 기준 `PATH` 의 `lean` 과 `lake`, `v4.34.1` 로 고정된 `mise` `http:lean` 설치 순으로 찾는다. 찾은 바이너리는 모두 `v4.34.1` 을 보고해야 한다. 다른 고정 버전이나 버전이면 2로 종료한다.
- Lake 패키지에서 실행하면 그 자리에서 `lake setup-file` 을 호출한다. `lake setup-file` 은 gitignore 된 `.lake/` 폴더를 쓰고, 패키지에 `lake-manifest.json` 이 없으면 만들 수 있다. `.lake/` 가 checkout 에 섞이지 않도록 먼저 Lake 패키지를 임시 폴더로 복사한다.

## TLA+ 작업 흐름

### spec 쓰기

- 사용자가 동의한 규칙마다 `INVARIANT` 로 쓴다. 규칙은 화면, 결과, 저장된 값, 메시지를 검사할 수 있다. 규칙에 필요한 변수는 추가하고, 규칙이 성립하게 만들려고 규칙을 약하게 바꾸지 않는다.
- `Next` 는 `YouPressPlay \/ YouPressStop` 처럼 action 의 논리합으로 쓴다. 그러지 않으면 TLC 가 모든 단계를 `Next` 로 부른다.
- 나가는 단계가 없는 상태는 올바른 끝 상태여도 `NoDeadlock` 을 깬다. `INVARIANT` 나 `PROPERTY` 가 이미 `NoDeadlock` 을 쓰고 있으면 규칙 이름은 `CHECK_DEADLOCK` 이다. `Done == phase \in {"paid", "failed"} /\ UNCHANGED vars` 같은 아무것도 하지 않는 끝 상태 action 을 `Next` 에 추가하고, `step()` 에서 라벨을 붙인다.

### TLA+ 차트 고르기

사용자의 상태 라벨, 화살표 라벨, 단계(phase), 색, 제목은 `--view FILE` 모듈에 넣는다. 그 모듈의 `state(vars)` export 가 차트 모양을 고른다.

- 문자열은 평평한 차트를 그린다: `export const state = (v) => (v.paid ? "Paid" : "Paying");`
- 배열은 부모 상태를 그린다: `export const state = (v) => v.main.split(".");`
- 객체는 키마다 병렬 영역 하나를 그린다: `export const state = (v) => ({ Playback: v.playback, Volume: v.volume });`

상태 라벨은 "Paying" 이나 "Lease held, write pending" 처럼 사용자가 보거나 신경 쓰는 것으로, 변수 이름 없이 붙인다. `vars` 에서 TLA+ sequence 는 1부터 시작하는 키를 가진 객체이므로 `v.pc[1]` 이 `pc[1]` 이다. set 은 배열이다.

`step(action, from, to)` 를 export 해서 TLC action 이름과 전후 `vars` 로 화살표에 라벨을 붙인다. "you press play" 나 "the connect fails" 처럼 사용자가 보는 일을 코드나 TLA+ action 이름 없이 쓴다. 두 action 이 같은 차트 전이를 만들면 같은 라벨을 줘서 화살표 하나를 공유하게 한다.

단계에 조건이 필요하면 `you press play [while the file loads]` 처럼 사용자의 말로 대괄호에 붙인다. 영역 차트에서는 다른 영역에 대한 대괄호를 생략한다. 명령이 `[when Offline]` 같은 다른 영역 조건을 자동으로 붙이고, 직접 쓴 대괄호가 그것을 덮어쓴다. 라벨이 없는 값이 대상 상태를 정하면 "the roster read fails" 처럼 결과를 라벨에 적는다.

view 는 선택 속성 세 개를 더 export 할 수 있다.

- `group(vars)` 는 단계 이름을 반환한다. 차트 상태 하나에 속한 모델 상태들이 서로 다른 그룹이면 그 차트 상태에는 색이 없다.
- `colors` 는 그룹 이름마다 `blue`, `orange`, `purple`, `yellow`, `teal`, `tan`, `pink` 중 하나를 매핑한다.
- `title` 은 차트 제목을 정한다.

`state()`, `group()`, `step()` 은 인자에만 의존하게 만든다. 명령은 `state()` 와 `group()` 을 모델 상태마다 많아야 한 번, `step()` 을 단계마다 많아야 한 번 호출하고, 그 답을 차트와 `report.md` 양쪽에 재사용한다.

차트는 한 상태 라벨 안에 머무는 단계를 뺀다. 사용자가 그런 단계를 봐야 하면 라벨을 나눈다.

화살표는 20개 이하를 목표로 한다. 먼저 `state()` 라벨을 거칠게 만든다. 비슷하게 동작하는 값을 합치고, 돌아와도 아무것도 바뀌지 않는 진행 중 호출처럼 사용자에게 필요 없는 세부는 뺀다. 버그 경로의 상태와 표시는 모두 남긴다. `breaks` 상태를 `mayBreak` 로 바꾸거나 서로 다른 규칙을 깨는 상태를 합치지 않는다. 그래도 차트가 너무 복잡하면 전체 리셋이나 중복 화살표처럼 필요 없는 단계에 대해 `step()` 에서 `null` 을 반환한다. 단계를 숨길 때는 네 가지 규칙을 따른다.

- 모든 차트 상태가 시작 상태에서 화살표로 도달 가능하게 둔다.
- 모델에서 나아갈 수 있는 차트 상태마다 나가는 화살표를 적어도 하나 남긴다.
- 한 화살표 뒤의 단계는 모두 숨기거나 하나도 숨기지 않는다. 그래야 조건이 좁아지지 않는다.
- 숨긴 단계는 넘겨줄 때 적는다.

### TLA+ 보고서 읽기

- 차트 상태 뒤의 모델 상태가 모두 규칙을 깨면 `breaks`, 일부만 깨면 `mayBreak` 가 붙는다. Legend 는 표시마다 깨진 규칙을 나열하고 여러 규칙을 한 표시에 합치므로, 넘겨줄 때 어느 상태가 어느 규칙을 깨는지 밝힌다. 영역 차트에서는 그 상태를 포함하는 영역 상태 조합이 모두 규칙을 깰 수 있을 때 그 상태에 표시가 붙는다. 어떤 조합이 규칙을 깰 수 있는데 그 조합의 어느 상태에도 표시가 없으면, 그 조합의 모든 상태에 표시가 붙는다.
- TLC 는 깨진 상태 너머까지 탐색하므로 차트에는 버그 이후 상태도 들어가고, 경계 없는 모델은 끝없이 돌 수 있다. 상수를 작게 두거나 `CONSTRAINT` 를 추가한다.
- `VIEW` 나 `SYMMETRY` 가 있으면 TLC 는 동등한 상태를 대표 상태 하나로 접는다. 화살표가 단계가 실제로 도달한 상태 대신 그 대표 상태를 가리킬 수 있고, 그럴 때 `report.md` 에 적힌다.
- TLC 는 `CONSTRAINT` 나 `ACTION_CONSTRAINT` 너머의 상태에서도 규칙을 검사하지만, 그 상태를 탐색하거나 deadlock 을 검사하지는 않는다. 차트는 가장 짧은 버그 경로가 거기서 끝날 때만 경계 밖 상태를 그리고, `report.md` 가 그 경로를 준다. TLC 는 `ACTION_CONSTRAINT` 로 제외된 단계 뒤에도 규칙을 검사한다. 다른 경로가 다음 상태에 도달하더라도 그렇다. 차트는 가장 짧은 버그 경로가 제외된 단계로 끝날 때만 그 단계를 그린다.
- 명령은 config 그대로 워커 하나로 TLC 를 돌린다. 규칙이 깨지면 그 규칙을 빼고 깨지는 규칙이 없을 때까지 TLC 를 다시 돌린다. 첫 깨짐 이후의 재실행은 서로 다른 상태 100,000개에서 멈춘다. 재실행이 그 한도에 닿거나 오류로 멈추면 `report.md` 는 건너뛴 규칙을 "Rules not checked" 아래에 적고 차트는 그 규칙을 표시하지 않는다. 그 규칙은 성립할 수도 깨질 수도 있다. 검사하려면 깨진 규칙을 config 에서 빼거나 모델을 줄인다. 한도 모듈이 TLC 의 변수 순서를 바꾸므로 `PROPERTY` 재실행은 다른 반례를 돌려줄 수 있다.
- `tlc.out` 에는 config 그대로 돌린 TLC 출력이 들어 있다. 차트가 깨진 규칙의 버그 경로를 빼면 `tlc-RULE.out` 에 그 규칙을 찾은 실행의 출력이 들어 있다. Java 가 `-XX:+UseParallelGC` 로 돌고 TLC 가 첫 경고를 반복하면, TLC 가 `-tool` 출력에서 중복을 빼므로 `tlc.out` 에는 그 경고가 한 번만 기록된다.

## Lean 4 작업 흐름

한 번 실행하면 `FILE.lean` 을 한 번 elaborate 하고 `--out` 에 파일을 최대 네 개 쓴다.

- `lemmas.mmd` 는 정리 의존성 `flowchart TD` 를 노드 60개 한도로 그린다. 각 보조정리는 단어나 절 경계에서 자른 docstring 요약을 짧은 이름 위에 먼저 보여주고, 범례에 `Arrows mean uses` 가 적힌다. 실선 간선은 컴파일러 보조 정의만 건너간다. 점선 `via def` 간선은 사용자 정의, opaque, inductive 를 건너간다. 굵은 간선은 증명되지 않은 가장 짧은 경로를 따라간다.
- `proof.mmd` 는 정리에 tactic 단계가 있으면 증명 트리 `flowchart TD` 를 블록 40개 한도로 그린다. 상자는 타입과 binder 머리말을 빼고, 중첩된 분기에서 `mp.` 같은 반복되는 부모 접두사를 지운다. 표준 Lean case 태그 `mp`, `mpr`, `inl`, `inr`, `zero`, `succ`, `nil`, `cons`, `true`, `false` 를 쉬운 말로 옮긴다. `--tactics` 가 없으면 상자는 tactic 스크립트 원문을 빼고 주장, 새 지역 가정, 호출한 보조정리, 결과를 보여준다. 결과는 `Proven`, `Unproven gap (sorry)`, `Failing step`, `Open goal`, `Depends on unproven gap` 중 하나다.
- `report.md` 는 감사 판정, 증명되지 않은 가장 짧은 경로, 전체 공리 목록, 블록별로 자르지 않은 가정·목표·tactic 스크립트, 보조정리 명제, 대상 정리로 범위를 좁힌 Lean 진단을 나열한다.
- `facts.json` 은 `scripts/lean/Extract.lean` 이 만든 `format: 1` JSON 을 저장한다.

### Lean 4 view 쓰기

쉬운 말 제목, 주장 요약, 그룹 이름, 분기 설명은 `--view FILE` 모듈에 넣는다.

- `title` 은 문자열이나 `{ lemmas?: string, proof?: string }` 이다.
- `lemma(info)` 는 쉬운 말 문자열, `{ label, group?, hide? }`, 깨끗한 보조 보조정리를 숨기는 `null`, 또는 `undefined` 를 반환한다.
- `group(info)` 는 모듈 이름 원문을 대신할 쉬운 말 subgraph 제목, `null`, 또는 `undefined` 를 반환한다.
- `branch(info)` 는 증명 트리 노드에 대해 쉬운 말 문자열이나 `{ label, detail? }` 을 반환한다. `info` 에는 `"root"`, `"root.0"` 같은 안정적인 `id` 값과 `goal`, `newHyps`, `tactics`, `lemmas`, `status`, `caseTag`, `rawCaseTag`, `depth`, `isRoot`, `isLeaf`, `times` 가 들어 있다. `times > 1` 이 서로 다른 목표의 분기를 접으면 `info.goal` 은 `""` 이고 `info.newHyps` 는 비어 있다.
- `caseLabel(tag, info)` 는 분기 간선에 붙일 쉬운 말 라벨이나 `undefined` 를 반환한다.

컴파일러는 건전성 규칙 세 가지를 강제한다.

- view 는 대상 정리, `sorry` 나 실패한 단계가 있는 노드, 사용자 정의 공리, 네이티브 계산 노드, 증명되지 않은 빈틈이나 공리에 의존하는 보조정리를 절대 숨길 수 없다. view 가 이 중 하나를 숨기려 하면 명령은 2로 종료한다.
- view 는 신뢰 등급을 바꾸거나 증명되지 않은 분기를 초록색으로 바꿀 수 없다. 상태 클래스, 빨강·주황 모양, 굵은 간선, 신뢰 배지는 항상 Lean 사실에서 나온다.
- view 가 깨끗한 보조 보조정리를 숨기면 컴파일러는 그것을 건너는 전이적 의존 간선을 이어주고, `checkAxioms` 가 `Lean.collectAxioms` 와 계속 일치하도록 모든 공리를 보존하며, 숨긴 개수를 차트 범례와 `report.md` 에 기록한다.

### 종료 코드와 신뢰 경계

- `0` 은 `propext`, `Classical.choice`, `Quot.sound` 까지만 쓰는 닫힌 증명이다.
- `1` 은 감사 지적이다: `sorry`, 대상 정리의 실패한 단계, 열린 목표, `native_decide` 나 `Lean.ofReduceBool` 같은 검사되지 않은 네이티브 코드, 사용자 정의 공리.
- `2` 는 잘못된 인자, 잘못된 `--view` export 나 건전성 위반, 지원하지 않는 Lean 고정 버전, `module` 헤더 파일, 없거나 모호한 정리, `checkAxioms` 나 `checkTree` 불변식 실패다.
- `130` 이나 `143` 은 `SIGINT` 나 `SIGTERM` 이 실행을 멈추고 워커 프로세스 그룹을 죽였으며 아무것도 쓰지 않았다는 뜻이다.

tactic 추출은 패키지 코드를 elaborate 하므로, Lean 차트는 증명을 설명할 뿐 독립 빌드나 공리 검증 게이트를 대신하지 않는다.

## 차트 보여주기

TLA+ 는 `chart.mmd` 를, Lean 4 는 `lemmas.mmd` 를 먼저 보여주고 선택적인 상세 보기로 `proof.mmd` 를 `mermaid` 코드 블록으로 보여준다.

TLA+ 의 차트 예산은 config 그대로 TLC 가 센 상태 500개다. 500개를 넘으면 명령은 버그 경로만 그리고, 깨지는 규칙이 없으면 `chart.mmd` 를 쓰지 않는다. 그래도 규칙은 모두 검사하고, `report.md` 가 상태 수와 각 버그 경로를 준다. 전체 그래프를 그리려면 모델을 줄인다.

사용자가 이미지를 원하거나 차트가 텍스트로 읽기에 너무 크면 `references/render.md` 에 따라 Pele 로 렌더링한다. 사용자가 요청하지 않으면 다른 렌더러를 쓰지 않는다.

## 넘겨주기

사용자에게 각 차트, 그 Mermaid 텍스트, 새 `--out` 폴더에 파일을 다시 만드는 명령을 준다.

- TLA+ 는 버그마다 한 줄씩 규칙, 그 규칙에 대한 사용자의 문장, `report.md` 의 번호 붙은 경로를 적는다. 모델이 빠뜨린 것과 `--view` 로 숨긴 단계를 밝힌다.
- Lean 4 는 쉬운 말 보조정리 차트 `lemmas.mmd` 를 먼저 내고 선택적인 상세 보기로 `proof.mmd` 를 넣는다. 증명되지 않은 경로 각각과 `report.md` 의 종료 판정을 나열하고, `--view` 로 숨긴 보조 보조정리를 적는다.

TLA+ 모델이 코드를 묘사하면, 각 버그 경로를 action 하나당 한 단계씩 실제 코드에 대해 테스트나 실제 재현으로 다시 돌린다. 버그가 일어나지 않으면 반대로 증명할 때까지 모델이 틀렸다고 본다.
