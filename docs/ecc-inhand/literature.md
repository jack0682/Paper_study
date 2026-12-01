# 논문 후보와 적용 범위

[문서 목록](README.md). 2026-11-30 논의 당시 확인한 공식 자료를 요약합니다.
이 목록은 재현 완료 목록이 아니며, 최신 요청에 따라 최종 기반 논문·정책은 아직 선정하지 않았습니다.
시각적 인상은 추천 판단이고, 실행 가능성·성공률은 별도 검증 사항입니다.

## 처음 검토한 영상 데모 후보

| 후보 | 당시 관심 이유 | 재현 범위와 한계 |
| --- | --- | --- |
| [Eureka](https://eureka-research.github.io/), ICLR 2024 | 손가락 협응이 잘 드러나는 펜 돌리기 | [공식 코드](https://github.com/eureka-research/Eureka)에 펜 회전 체크포인트와 테스트 명령. Isaac Gym Preview 4 사용. 기본 렌더와 논문의 Omniverse 영상은 다름 |
| [DexMachina](https://project-dexmachina.github.io/), 2025 preprint | 양손으로 관절 물체를 조작하고 다른 손으로 확장하는 연구 | [공식 코드](https://github.com/MandiZhao/dexmachina)는 수정 Genesis·rl-games 사용. 새 손 처리 지침은 있으나 완성된 모든 과제 체크포인트 묶음은 확인하지 못함 |
| [ManipTrans](https://maniptrans.github.io/), CVPR 2025 | 펜 뚜껑 끼우기·병뚜껑 조작 등 조립성 장면 | [공식 코드](https://github.com/ManipTrans/ManipTrans)의 일반 imitator와 최종 task residual 정책은 구별. 데이터·물체 전처리·MANO/SMPL-X 등 준비 필요 |
| [RoboPianist](https://kzakka.com/robopianist/), CoRL 2023 | 양손 피아노 연주로 목표가 즉시 이해되는 영상 | [공식 코드](https://github.com/google-research/robopianist)는 MuJoCo 기반. 짧은 곡의 pretrained tutorial이 있으며 모든 곡의 정책 공개를 뜻하지 않음 |

관련 논문: [Eureka, arXiv 2310.12931](https://arxiv.org/abs/2310.12931),
[DexMachina, 2505.24853](https://arxiv.org/abs/2505.24853),
[ManipTrans, 2503.21860](https://arxiv.org/abs/2503.21860),
[RoboPianist, 2304.04150](https://arxiv.org/abs/2304.04150).

당시에는 Eureka 펜 회전을 먼저 재현하고 구형 런타임이 막히면 RoboPianist의 작은 튜토리얼을 검토하는 안이었습니다.
Eureka 가중치 파일의 존재는 확인했지만 로드·실행하지 않았습니다.
ManipTrans의 데이터 궤적 재생은 폐루프 정책 실행과 다릅니다.
RoboPianist 저장소는 당시 확인한 페이지에 2026-01-06 archive로 표시됐습니다.
이 상태 기록은 영구적인 배포 상태 보장이 아닙니다.

ROBOTIS 모델로 바꾸는 것은 시각 자산만 교체하는 작업이 아닙니다.
관절 구성, 제어, 접촉, 물체와의 기하 관계가 달라 재학습이 필요할 수 있습니다.
[ROBOTIS HX5-D20 시뮬레이션 문서](https://docs.robotis.com/docs/systems/hx5_d20/simulation/)의 모델 제공과
다른 손의 정책 호환성은 별개의 문제입니다.

## RX 방향 전환에서 추가 검토한 연구

[Composing Dextrous Grasping and In-hand Manipulation via Scoring with a Reinforcement Learning Critic](https://arxiv.org/abs/2505.13253)
(Roestel 외, ICRA 2025; [기관 기록](https://elib.dlr.de/218580/))을 개념적 참고로 검토했습니다.
핵심은 생성된 안정 파지 후보를 **목표 조작의 성공을 예측하는 critic 점수**로 순위화하고 선택하는 것입니다.
이는 빈에서 선택한 물체의 여러 집기 후보 중 후속 조작에 유리한 파지를 고르는 관점과 직접 연결됩니다.
여러 물체 중 대상을 바꾸는 선택까지 확장한다면 원래의 무작위 대상 조건과 구별하고 탐색 시간·실패를 포함합니다.
같은 초기 파지를 고정한 인핸드 비교와, 초기 파지 선택을 개선한 전체 공정 비교를 분리합니다.

[원문 II-B와 III-B/C](https://arxiv.org/html/2505.13253v1)는 성공 기준 0.4 rad(약 23도)와
학습된 sparse critic을 이용한 후보 순위화를 설명합니다. 이 허용치를 정밀 삽입 판정에 가져오지 않습니다.
리뷰에서 비교한 기존 축 허용치도 편심 위상 공차가 아니므로 목표 기준은 정렬대 기록과 CAD로 확정합니다.

코드·학습 가중치 미공개는 리뷰어의 확인 보고입니다. 2026-12-01 재조회에서 논문이 연결한
[저자 프로젝트 경로](https://aidx-lab.org/manipulation/icra25/)는 404였고 공식 실행 패키지는 검증하지 못했습니다.
“현재 어디에도 공개되지 않았다”고 단정하지 않으며 개념적 참고로 두고 즉시 재현 의존성으로 사용하지 않습니다.

## ECC 전체 자세 정렬에 가까운 세 연구

### A System for General In-Hand Object Re-Orientation

Chen, Xu, Agrawal, CoRL 2021.
[논문](https://arxiv.org/abs/2111.03043) · [저자 프로젝트](https://taochenshh.github.io/projects/in-hand-reorientation).

목표 orientation에 맞추는 문제, PPO 학습, privileged teacher와 DAgger student 구성을 참고했습니다.
다양한 물체와 손 방향을 다루지만 원 논문은 실제 로봇 실험을 하지 않았다고 명시합니다.
우리 작업에는 “현재 상태와 목표 자세를 받아 손안에서 재배향한다”는 문제 정의가 가깝습니다.
알려진 pose를 전제로 한다면 처음부터 시각 student를 학습할 필요는 없다는 설계 해석이 가능합니다.
기존 비공개 구현의 teacher–student runner 구성은 이번 소스 점검에서 확인했습니다.
집기·삽입 student 학습은 리뷰어 보고로 구별하고 checkpoint·관측 계약을 확인합니다.
따라서 해당 틀을 새로 만드는 일은 기본 계획에서 제외하며, 필요한 센서 조건에서 재사용을 검토합니다.
이 사실이 Chen 논문을 그대로 재현했거나 새 정책까지 선정했다는 뜻은 아닙니다.

저자 페이지의 [dexenv 코드 링크](https://github.com/Improbable-AI/dexenv)는 확인 당시
Visual Dexterity 2023의 D'Claw·Isaac Gym Preview 3 구현을 가리켰습니다.
따라서 2021 논문 그대로의 HX5 실행 패키지가 있다고 취급하지 않습니다.

### DeXtreme: Transfer of Agile In-hand Manipulation from Simulation to Reality

Handa 외, arXiv 2022, 공식 코드 문서 기준 ICRA 2023.
[논문](https://arxiv.org/abs/2210.13702) · [프로젝트](https://dextreme.org/) ·
[공식 구현 설명](https://github.com/isaac-sim/IsaacGymEnvs/blob/main/docs/dextreme.md).

Allegro 손의 큐브 목표 자세 조작, PPO, 비대칭 actor–critic,
domain randomization과 실제 로봇 전이를 참고했습니다.
보상·행동·강건성 구성의 참고이지 ECC/HX5 지그 삽입의 검증 결과는 아닙니다.
주요 과제의 0.4 rad 성공 허용 오차는 정밀 지그의 허용 오차로 가져올 수 없습니다.
목표 달성 후 다른 목표를 계속 제시하는 구성도 한 목표에서 멈추고 유지해야 하는 삽입 준비와 다릅니다.

원 연구의 다중 GPU 구성과 성능을 96 GB GPU 한 장의 학습 시간으로 그대로 환산하지 않습니다.
논문을 참고하더라도 센서·행동·목표·종료 조건을 현재 과제에 맞춰 다시 정의해야 합니다.

### AnyRotate: Gravity-Invariant In-Hand Object Rotation with Sim-to-Real Touch

Yang 외, CoRL 2024, proceedings 출판 2025.
[논문](https://arxiv.org/abs/2405.07391) · [프로젝트](https://maxyang27896.github.io/anyrotate/) ·
[PMLR](https://proceedings.mlr.press/v270/yang25c.html).

풍부한 촉각을 쓰는 Allegro에서 손과 중력 방향이 달라져도 여러 축으로 회전하는 연구입니다.
운반 중 손 방향 변화와 접촉 강건성의 참고가 됩니다.
연속 회전은 정확한 목표에서 멈춘 뒤 삽입하는 것과 다르며,
HX5에 같은 촉각 장치가 있다고 가정할 수 없습니다.
확인한 저자 페이지에서 공식 실행 코드 링크를 검증하지 못했으므로 첫 구현의 필수 의존성으로 잡지 않았습니다.

## 후속 조사: 실제 조립과 단계 연결

2026-12-01 [추가 조사](research-update.md)는 POISE 외에 Play2Perfect,
Sequential Dexterity, IndustReal을 검토하고 공식 코드의 확인 revision을 기록합니다.
앞선 데모 후보 목록과 구별되는 후속 연구 방향이며 정책 채택 결정은 아닙니다.
실행 설계는 [파일럿 프로토콜](pilot-protocol.md)에 연결합니다.

## 무엇을 가져오고 무엇을 새로 확인해야 하는가

| 관점 | 참고할 내용 | ECC에서 추가로 필요한 검증 |
| --- | --- | --- |
| 목표 자세 재배향 | Chen, DeXtreme의 goal-conditioned 구성 | 편심 방향, 정지·유지, 위치 변화, 손가락·지그 간섭 |
| 운반·중력 변화 | AnyRotate의 접촉 강건성 관점 | 실제 운반 경로의 손 기준 중력, HX5에서 제공 가능한 관측 |
| 초기 파지 선택 | critic 기반 조작 가능성 평가 | 좋은 파지 선택만으로 얻는 이득과 손안 조정의 추가 이득 |
| 영상 재현 | 공개 체크포인트와 렌더링 경로 | Blackwell 호환성, 실제 정책 rollout, 직접 촬영 가능 여부 |

구형 Isaac Gym 설치 지침을 Isaac Sim 5.1/Blackwell의 검증된 설치법으로 취급하지 않습니다.
[PyTorch 2.7의 Blackwell 지원 발표](https://pytorch.org/blog/pytorch-2-7/)는 호환성 점검의 참고이며,
PyTorch만 올리면 기존 시뮬레이터까지 호환된다는 증거가 아닙니다.

앞선 조사에서 초기 후보 네 편과 ECC 후보 세 편의 논문 정체성을 arXiv로 대조했습니다.
이는 서지 확인이며 재현·성능 확인이 아닙니다.
현재 단계에서 말할 수 있는 것은 작업 관련성을 가진 후보가 있다는 점입니다.
“어떤 파지든 삽입”, “새 방법의 우월성”, “실기 전이”, “학술적 신규성”은 아직 주장할 수 없습니다.
