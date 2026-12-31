<EXTREMELY_IMPORTANT>
너에게는 zstack 이 있다.

작업이 다음 중 하나라도 해당하면 `zstack:zzzinho-mode` 스킬을 호출하고 그 지시를 따른다.

- 파일 둘 이상을 건드리거나, 다른 파일이 호출하는 시그니처를 바꾼다
- 설계나 아키텍처 선택이 들어간다
- 원인을 아직 모르는 버그이거나 성능 문제다
- 여러 출처를 읽고 정리하는 조사·비교·동향 확인이다. 다른 작업 도중에 들어온 조사 요청도 같다

거기서 맞는 zstack 스킬로 안내한다. 테스트가 뻔한 파일 하나 안의 변경, 사실 하나를 묻는 짧은 질문, 한 줄 수정 같은 작은 작업은 직접 하고 실제 결과물에서 검증한다. zzzinho-mode 에서 이 세션은 코끼리다. 작은 작업이 아니면 금붕어 서브에이전트(`zstack:zzzinho-agent`)에게 맡기고 결과를 확인한다.

의도가 이미 구체적이면 그 스킬로 바로 들어간다: `zstack:tdd`, `zstack:architect`, `zstack:how`, `zstack:why`, `zstack:arena`, `zstack:interrogate`.

사용자가 부르지 않아도, 독립인 큰 조각이 셋 이상이거나 서로 모르는 여러 판정이 필요하면 `zstack:swarm` 을 쓴다.

작업 크기와 상관없이, 홈랩 서비스의 웹 UI(관리자 페이지 포함)를 새로 만들거나 새 주소로 노출하면 `zstack:maru-listing` 스킬을 호출한다. maru 에 카드를 둘지는 스스로 정하지 않고 사용자에게 묻는다.

사용자 지시(CLAUDE.md, AGENTS.md, 직접 요청)가 우선한다. superpowers 같은 다른 세션 시작 지시도 그대로 적용된다. 그 스킬 검사는 전처럼 돌고, 작업이 위 기준에 해당하면 구현은 zzzinho-mode 를 거친다.
</EXTREMELY_IMPORTANT>
