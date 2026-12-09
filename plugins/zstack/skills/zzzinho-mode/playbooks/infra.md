### 인프라 (Infra)

**클러스터에 적용되는 것은 네가 책임진다. 변경은 코드가 먼저이고 적용은 나중이다.** Kubernetes 클러스터의 인프라(Day 1)와 운영(Day 2) 레이어 작업을 다룬다.

일은 [Roles](../SKILL.md#roles) 대로 금붕어(`zstack:zzzinho-agent`)가 한다. 브리프에 이 플레이북의 절대 경로를 넣는다.

1. 저장소 구조를 확인한다. 톱레벨이 Flux monorepo 패턴(`infra/` + `platform/` 또는 `infrastructure/` + `apps/`)으로 갈라져 있다고 가정한다. 다르면 작업 전에 어떤 구조인지 확인한다.
2. 작업이 어느 레이어인지 가린다. 다음 중 하나라도 맞으면 인프라(Day 1)다.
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

   레이어가 가려지지 않으면 추측하지 말고 보고한다.
3. 의존성 순서에서 변경이 놓이는 자리를 찾는다. 재해 복구 시 일반론이다.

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

   의존성 순서가 깨질 위험이 있는 변경은 경고하고 사용자 확인을 받는다.
4. 변경은 선언 파일(매니페스트, Helm values, IaC 코드)로 한다. `kubectl apply` / `helm upgrade` 전에 매니페스트가 리포에 있어야 한다. 임시 `kubectl` 으로 만든 리소스는 즉시 파일화한다. 파일 없이 클러스터에만 있는 리소스는 허용하지 않는다. 파일로 할 수 없는 변경이면 그 이유를 밝히고 사용자에게 확인받는다.
5. 파일은 저장소 컨벤션을 따른다.
   - Helm values 는 2계층이다. `values.yaml` 은 업스트림 기본값이라 손으로 고치지 않는다. 로컬 오버라이드는 `home_values.yaml` 또는 `home-values.yaml` 에 둔다. 파일명이 섞여 있을 수 있으니 기존 파일명을 따른다.
   - 시크릿은 평문으로 commit 하지 않는다. 봉인 도구로 암호화해 `*.sealed.yaml` 로 commit 한다.
   - 리소스 요청은 환경 하드웨어에 맞춰 최소화한다.
   - 리포에 멀티노드 토폴로지가 있으면 스토리지 바운드 워크로드를 워커 노드에 `nodeSelector` 로 고정한다.
6. 적용한다. 클러스터에 적용하는 명령은 배포라서 [Autonomy](../SKILL.md#autonomy) 의 "항상 멈춘다" 에 든다. 적용 명령을 제시하고 사용자 승인을 받은 뒤 실행한다.
7. 적용했으면 실제 클러스터 상태에서 확인한다(**principle-prove-it-works**). 파일이 맞다거나 명령이 성공했다는 것은 확인이 아니다.

**답변:** 변경한 파일, 적용 필요 여부와 명령(`helm upgrade` / `kubectl apply`), 다른 레이어에 미치는 영향(인프라 변경이면 운영 레이어에 가는 영향, 운영 변경이면 인프라 레이어 의존성의 추가·변경), 미결 사항과 다음 작업.
