# 인프라 참고 자료

Infra 플레이북(`../playbooks/infra.md`)의 단계에서 찾아본다.

## 레이어 판별

다음 중 하나라도 맞으면 인프라(Day 1)다.

- 재설치 시 가장 먼저 와야 한다.
- 테넌트가 소비하는 것이 아니라 클러스터 자체 작동을 위한 것이다.
- CRD 를 **공급**한다.
- 장애 시 클러스터 자체가 죽는다.

다음 중 하나라도 맞으면 운영(Day 2)이다.

- 클러스터가 부팅된 **후** 그 위에서 동작한다.
- 테넌트(또는 미래의 나)가 **소비**하는 서비스다.
- CRD 를 **사용**한다.
- 장애 시 워크로드 일부만 죽고 클러스터 자체는 살아남는다.

경계 케이스는 컴포넌트는 인프라, 정책·인스턴스는 운영이다.

| 컴포넌트 | 인프라 | 운영 |
|---|---|---|
| Gateway API | CRD 공급 | Gateway / HTTPRoute / GRPCRoute 인스턴스 |
| cert-manager | 컨트롤러·웹훅, 루트 CA | `Certificate` CR, HTTPRoute 의 `certificateRefs`, 외부 ACME Issuer 정책 (회색) |
| Sealed/External Secrets | 봉인 컨트롤러·master key | 봉인된 `*.sealed.yaml` (사용 컴포넌트 옆에) |
| 서비스 메시 | base/CRD | 메시 컨트롤 플레인·Gateway 인스턴스 |

## 의존성 순서

재해 복구 시 일반론이다.

```
스토리지(CSI/StorageClass)
  → cert-manager → 루트 CA·ClusterIssuer
  → 시크릿 봉인 컨트롤러
  → VPN/메시 기반 (connector·operator)
  → CRD 공급자 (Gateway API, Cluster API, ...)
  → metrics-server
  → [여기서부터 운영 레이어]
  → 서비스 메시 base/CRD → 메시 컨트롤 플레인 → Gateway 인스턴스
  → cert-manager 위에서 발급되는 Certificate·Issuer 정책
  → 라우팅 (HTTPRoute, ReferenceGrant)
  → 서버리스 런타임 (Knative 등)
  → DB 오퍼레이터 → Cluster CR
  → 옵저버빌리티 스택
  → GitOps 도구
  → 레지스트리·오브젝트 스토리지
  → 앱 워크로드
```

## 파일 컨벤션

- Helm values 는 2계층이다. `values.yaml` 은 업스트림 기본값이라 손으로 고치지 않는다. 로컬 오버라이드는 `home_values.yaml` 또는 `home-values.yaml` 에 둔다. 파일명이 섞여 있을 수 있으니 기존 파일명을 따른다.
- 시크릿은 평문으로 commit 하지 않는다. 봉인 도구로 암호화해 `*.sealed.yaml` 로 commit 한다.
- 리소스 요청은 환경 하드웨어에 맞춰 최소화한다.
- 리포에 멀티노드 토폴로지가 있으면 스토리지 바운드 워크로드를 워커 노드에 `nodeSelector` 로 고정한다.
- 배포는 git 에 merge 하면 자동으로 반영되는 방식(GitOps 자동 반영)을 기본으로 한다. 손으로 하는 `helm upgrade` 는 그 방식으로 옮긴다.
- 배포 도구 안의 구분(예: Argo CD 의 프로젝트, 상위 앱, 권한 범위)은 처음부터 리포의 레이어 구분대로 나눈다. 전부를 기본 프로젝트나 묶음 하나에 넣지 않는다. 나중에 바꾸는 비용이 크다.
- 자격증명은 필요한 최소 권한(예: 읽기 전용)으로 만들고, 만든 것을 리포 문서에 남긴다.
- 내부 운영 도구(모니터링, 배포 도구 등)는 외부에 노출하지 않는다.
- 다른 세션이나 다른 프로젝트가 소유한 자원은 통보로 끝내지 않는다. 소유한 쪽과 협의하고 회신을 받은 뒤 건드린다. 다른 프로젝트의 리포를 고쳐야 하면 그 프로젝트 세션이 있으면 그쪽에 넘긴다.
- 구성이 어색하면(예: 파드 이름으로 직접 가리키기) 진행하기 전에 그것이 일반적인 방법인지 조사하고 표준 방식을 고른다.
- 기본값으로 되는 것에 설정을 덧붙이지 않는다. 넣으려는 설정이 기본 동작과 겹치는지 먼저 확인한다.
