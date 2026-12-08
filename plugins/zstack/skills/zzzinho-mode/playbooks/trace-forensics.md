### Trace 포렌식 (Trace forensics)

**산출물에서 나온 진단은 네가 책임진다.**

살아 있는 프로세스를 계측하는 **Runtime forensics** 와 다르다. 여기서는 캡처가 이미 있다. 산출물은 고정된 데이터셋이니 읽고, 다시 돌리지 않는다. 도구는 범용으로 둔다. cpuprofile 과 `.json.gz` 에는 DevTools 나 trace 파서, spindump 에는 텍스트 편집기, heapsnapshot 에는 쓰던 힙 도구.

1. 형식을 알아내고 맞는 도구로 연다. 큰 산출물은 서브에이전트에서 파싱하고(**principle-guard-the-context-window** 스킬) 줄인 지적만 메인 스레드에 둔다. 각 서브에이전트의 추론 수준은 Subagents 섹션에 따라 일에 맞게 고른다.
2. 날 산출물을 질의할 수 있는 형태로 바꾼다. trace 나 힙 스냅샷을 sqlite 에 샘플, 프레임, 노드당 한 행으로 덤프한다. 읽기 전에 질의 가능한 형태부터 만든다.
3. 원인으로 좁힌다. 시간을 가장 많이 차지하는 프레임을 질의하고 call tree 를 따라 hot path 까지 간다. 누수면 누수된 객체에서 GC root 까지 retainer chain 을 따라간다. spindump 면 CPU 위에 멈춰 있거나 막힌 스레드와 그 대기 이유를 찾는다.
4. 소스에 귀속시킨다. 산출물 자체의 심볼로 hot 프레임을 파일, 심볼, 줄에 대응시킨다. 소스 매핑이 없는 프레임은 아직 진단이 아니다. 심볼을 풀거나, 산출물에 심볼이 없다고 분명히 말한다.
5. 짝을 이루는 캡처가 있으면 전후 산출물을 diff 해 확인한다. 없으면 확인된 원인이 아니라 산출물이 뒷받침하는 가장 강한 가설로 표시한다.
6. 출처를 단 진단을 넘긴다. 요청이 없으면 수정하지 않는다. 원인이 밝혀지면 Bug fix 나 Perf issue 로 보낸다. throughput checkpoint 는 한 줄로 둔다: `throughput checkpoint: n/a, read-only forensics`.

**답변:** 산출물과 형식, 줄인 지적, 소스 위치, 산출물 경로, 짝을 이루는 캡처로 확인됐는지.
