# 환경 구성과 기존 코드 점검

[문서 목록](README.md). 아래 설정과 소스 관찰은 논의 시점의 기록입니다.
최신 요청은 기존 정책·방법을 초기화한 것이므로 이 코드 구성이 새 구현의 의무사항은 아닙니다.

요청한 장면 구현은 [Isaac Sim 장면 구축 계획](isaac-scene-plan.md)을 따릅니다.
Coder/GPU 준비는 별도 [실행 기반 참고](environment-setup-plan.md)입니다.

## Coder 개발 환경

GPU 클러스터 k3s에서 Coder `model-dev` 개인 환경을 쓰는 안내를 바탕으로 진행했습니다.
로컬 CLI 확인, 로그인, SSH 설정 갱신은 성공했습니다.
내부 주소 대신 아래에서는 `<CODER_URL>`을 사용합니다.

```bash
which coder
coder login <CODER_URL>
coder config-ssh --yes
```

로그인 직후에는 workspace가 없었습니다. 이후 다음 구성을 실제로 제출했습니다.

| 항목 | 제출한 값 | 해석 |
| --- | --- | --- |
| GPU | 전체 96 GB GPU 1장 | 사용자가 요청한 전용 전체 GPU 구성. 실제 할당은 미확인 |
| CPU | 16코어 | 초기 요청값, 측정으로 정한 최소 사양이 아님 |
| RAM | 128 GiB | 초기 요청값 |
| 작업 이미지 | `custom-isaac-sim:5.1.0-webrtc` | 이미지 이름만으로 Isaac Lab 설치 여부를 알 수 없음 |
| 영속 홈 | SSD, 200 GiB 요청 | 템플릿 안내상 엄격한 사용량 상한과는 구별 |
| 추가 마운트 경로 | 모두 공란 | 당시 제출에서 추가 마운트는 필수 입력이 아니었음 |

화면에 있던 다른 선택지는 기본 PyTorch 25.01, MMDetection 2.0.2,
`frontier-groot-zenoh:0.1.0-amd64`, `isaac-sim-tutorial:5.1.0-webrtc`였습니다.
다른 이미지를 실험해 성능 비교한 것은 아닙니다.

마운트는 외부 저장소를 컨테이너 안의 특정 경로로 연결하는 것입니다.
영속 홈과 추가 공유 저장소 마운트는 별개이며, 필요한 데이터가 추가 저장소에 있을 때 해당 경로가 필요합니다.
선택지의 공란이 허용됐다고 모든 파일이 영속적으로 보존되는 것은 아닙니다.
이미지 변경·재시작 시 홈과 추가 마운트 밖의 파일은 유지되지 않을 수 있으므로
코드, 체크포인트, 로그, 자산을 실제 영속 경로에 저장해야 합니다.

## 생성 실패와 확인할 사항

PVC 생성 후 Pod 생성 대기 메시지가 반복됐고, 5분 후 아래 오류로 끝났습니다.

```text
kubernetes_pod.workspace[0]: Creation errored after 5m0s
Error: client rate limiter Wait returned an error: context deadline exceeded
on main.tf line 401, in resource "kubernetes_pod" "workspace"
```

후속 Coder 상태는 Failed였고 연결 가능한 agent가 확인되지 않았습니다.
생성 중 SSH 시도도 banner 교환 단계에서 타임아웃됐으며 workspace 안에서 명령을 실행하지 못했습니다.
따라서 GPU 할당, Isaac Sim 실행, Isaac Lab 설치, WebRTC 영상은 확인되지 않았습니다.

이 오류만으로 GPU 부족, 이미지 오류, 마운트 오류 또는 CPU 과다 요청이라고 단정할 수 없습니다.
원인 확인에는 해당 Pod의 Events/describe가 필요합니다.
Pod가 없다면 provisioner/API 로그에서 생성 경로를 봐야 합니다.
당시 계정에서는 템플릿 archive와 state 조회가 제한됐고 로컬 kubectl도 없어 클러스터 원인은 규명하지 못했습니다.
반복 삭제·재생성이나 공유 템플릿 변경은 수행하지 않았습니다.

환경 복구 후 확인 순서는 다음과 같습니다.

1. 빌드 성공과 agent 연결, SSH 실행 확인.
2. GPU 모델·수량·메모리, 실제 CPU/RAM 제한, 영속 홈과 shared memory 확인.
3. Isaac Sim·Isaac Lab·Python·PyTorch·드라이버 버전 기록.
4. GPU headless 물리 시뮬레이션과 평가용 렌더링을 각각 확인.
5. 한 환경의 2배 자산 장면을 검증한 뒤 병렬 환경 수를 늘림.

## GPU 운용 검토안

PRO 6000 96 GB에서 headless 학습, 5090에서 별도 체크포인트 평가·영상화를 제안했습니다.
멀티 GPU 학습을 처음부터 도입하기로 확정한 것은 아닙니다.
1→16개 환경으로 디버깅한 뒤 256/512/1024개에서 실제 처리량과 메모리를 측정하는 안입니다.
학습 장면을 손+물체 위주로 단순화하고 전체 빈·지그 장면은 연결 평가에 쓰는 것도 이전 제안입니다.
환경 수·수렴 시간·GPU 사용률을 아직 측정하지 않았습니다.

## rx_poc 코드의 당시 범위

아래 경로는 별도 `rx_poc` 저장소 기준입니다. 이 Paper_study 저장소에 구현이 들어 있다는 뜻이 아닙니다.
소스 점검 당시의 결론이며, 주석 속 과거 성능 수치는 이번 실행 결과로 옮기지 않았습니다.

| 기존 경로 | 확인한 내용과 공백 |
| --- | --- |
| `README.md` | RX 셀의 공정 실행·비전·장치 제어·HMI. 실장비 구성과 아래 RL 모델의 범위는 구별 |
| `rx_rl/source/rx_rl/rx_rl/assets/robots/ur5e_hx5.py` | UR5e 6관절과 HX5-D20 손 20관절 모델. 실제 액추에이터 한계·결합은 확인 필요 |
| `rx_rl/source/rx_rl/rx_rl/assets/props/cell_props.py` | ECC 자산과 크기. `ECC_NOMINAL_DIMS`는 지름·파지 길이·질량이며 XYZ가 아님 |
| `rx_rl/source/rx_rl/rx_rl/assets/props/jig_props.py` | 지그 오프셋·턱 열림·스톱과 런타임 `jaw_poses()` |
| `rx_rl/scripts/tools/build_part_colliders.py` | 부품 충돌체 생성. 당시 scale 인자 없음, 작업 경로 하드코딩 |
| `rx_rl/scripts/tools/build_jig.py` | 지그 생성. 시각·충돌 형상과 런타임 오프셋을 함께 확대해야 함 |
| `rx_rl/source/rx_rl/rx_rl/tasks/grasp/config/ur5e_hx5_plate/table_env_cfg.py` | 테이블 위 단일 직립 ECC 집기. 임의 자세·다물체 빈피킹이 이미 구현됐다는 근거가 아님 |
| `rx_rl/source/rx_rl/rx_rl/tasks/grasp/config/ur5e_hx5_jig/jig_env_cfg.py` | 잡힌 물체 bank에서 시작해 손가락과 손목을 보정하는 삽입. 기존 IK와 bank는 1배 조건 |
| `rx_rl/source/rx_rl/rx_rl/tasks/grasp/mdp/jig.py` | 축 정렬·안착·축 방향 이동·자동 닫힘·성공 판정. 편심 위상 판정은 공백 |
| `rx_rl/scripts/tools/grasp_bank.py`, `carry_bank.py` | 실제 잡힌 상태와 운반된 상태 수집. 2배에서 다시 생성해야 함 |
| `rx_rl/scripts/tools/chain_eval.py` | 한 물리 장면에서 집기→운반→삽입 연결. 새 빈·인핸드 과제 완성본은 아님 |
| `rx_rl/scripts/tools/inhand_spread.py` | 손 기준 물체 pose 분산·회전 진단. 목표 조건부 인핸드 trainer가 아님 |
| `rx_rl/scripts/reinforcement_learning/rsl_rl/train.py` | 기존 PPO 학습 진입점. 새 2배 과제는 미등록·미구현 |

추가로 점검했던 쟁점은 다음과 같습니다.

- 기존 `part_in_jig`는 축 위치·반경·축 기울기를 검사해 축 주위 위상 오류를 놓칠 수 있습니다.
- 원통 기반 충돌체가 리브를 근사하고 구멍을 채우는 부분이 있어, 실제 삽입면·편심 접촉은 별도 확인이 필요합니다.
- `mdp/parts.py`의 질량 기반 부품 구분은 경량화·질량 무작위화 시 함께 수정하거나 명시적 type ID로 대체해야 합니다.
- 손 모델의 토크 주석과 다른 모델 참조값 사이 차이가 있었으며, 마찰·중력 보상 설정도 실물 보정값으로 검증되지 않았습니다.
- 기존 삽입이 이미 손목과 손가락을 사용하므로 “손가락을 켰다”만으로 새 기여를 주장할 수 없습니다.

## 이전에 제안했던 변경 지도

이 지도는 구현 이력도, 현재 채택 계획도 아닙니다. 기존 방법 초기화 전 제안의 보존본입니다.

1. 공통 scale/mass 명세를 만들고 자산 생성기에 별도 2배 출력 경로를 추가.
2. 턱 런타임 좌표와 특징점에 같은 명세 적용, COM·관성·충돌 표시 검증.
3. 전체 자세·편심 판정과 삽입부 노출 조건 추가.
4. 2배에서 파지·운반 bank와 접근 IK 재생성.
5. 새 인핸드 과제와 유지 조건 작성, 연결 평가에 조정 단계 추가.
6. seed·실패 이유·물체 ID·pose·접촉·영상 시각을 함께 내보내기.

예전에 제안한 `ecc_scale_spec.py`, `mdp/inhand.py`,
`config/ur5e_hx5_ecc_scale2/` 및 `RxRL-InHand-ECC14-S2-UR5e-HX5-v0`는
현재 실행 가능한 파일·등록된 과제 이름이 아닙니다. 이 문서화 작업에서 rx_poc 코드를 변경하거나 학습을 실행하지 않았습니다.
