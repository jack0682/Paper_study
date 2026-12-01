# ECC 연구 보완: 손안 조작에서 실제 조립까지

조사일: 2026-12-01. [문서 목록](README.md) · [연구 방향](research-direction.md).
문헌·공식 코드 정적 조사이며, 다운로드한 정책의 실행이나 ECC 성능 검증은 아닙니다.
아래 적용안은 논문의 주장을 ECC로 확장한 **실험 제안**입니다.

## 1. 추천의 변화

하나의 논문을 통째로 이식하기보다 병목에 따라 참고할 구성을 고릅니다.
기존 POISE 중심 검토에 **Play2Perfect의 조립과 Sequential Dexterity의 단계 연결**을 추가합니다.

| 해결할 문제 | 우선 참고 | ECC에서 확인해야 할 것 |
| --- | --- | --- |
| 손 기준 위치·전체 자세 도달 | POISE | HX5에서 유지·접촉 전환이 가능한가 |
| 조작 능력을 정밀 조립으로 연결 | Play2Perfect | 외부 지그·편심·놓기·턱 닫힘까지 성립하는가 |
| 회전 성공 후 삽입 실패 | Sequential Dexterity | 실제 앞 단계 종료 상태에서 다음 제어기가 성공하는가 |
| 관통을 이용한 가짜 성공 | IndustReal | ECC 충돌체·간극에서 유효한 접촉 판정인가 |
| 처음부터 좋은 파지를 선택 | RL critic 기반 파지 선택 | 후보 탐색·실패 비용까지 세어도 인핸드가 필요한가 |

**먼저 ECC 단일 셀과 학습 없는 기본선을 만들고**, 별도 환경에서 공개 조립 정책 재생을 시도합니다.
원본 데모는 실행 기반 점검용입니다. ECC/HX5 성공으로 소개하거나 영상을 혼합하지 않습니다.
어느 알고리즘도 아직 채택하지 않았습니다.

## 2. 직접 재현 후보: Play2Perfect

[논문 v4](https://arxiv.org/html/2606.26428v4)는 6D 조작 사전학습 후 조립 미세조정을 연구합니다.
원 실험은 KUKA와 Sharpa를 사용하며, 일부 과제의 물체도 확대합니다.
이는 확대된 물체로 개발하는 참고 사례이지 ECC 2배 조건의 타당성 증명은 아닙니다.
또한 논문의 **0.5 mm 접촉 간극과 1 cm 목표 구성 판정 오차는 다른 값**입니다.
0.5 mm pose 정확도나 ECC의 성공 공차로 옮겨 쓰면 안 됩니다.
부록의 A6000 한 장 기준 사전학습 7일·미세조정 1일은 원 조건의 비용이며 Blackwell 소요 시간 예측이 아닙니다.
원 방법의 SAPG·recurrent actor를 단순 PPO·MLP로 바꾸면 변형 기본선으로 표시합니다.

[공식 저장소 고정 revision](https://github.com/kushal2000/play2perfect/tree/f67ef457e0929c3d0a87f597fbdf8ce583b9432b)은
Isaac Lab 학습·평가와 체크포인트 다운로드 경로를 제공합니다.
KUKA/Sharpa와 Flexiv/Wuji 구성이 있고 HX5는 포함되지 않습니다.
설치 문서의 Isaac Lab 2.3.2.post1 경로를 확인했지만 Blackwell 실행은 미검증입니다.
원본 재현 환경과 기존 ECC 환경을 분리하고 실제 설치된 패키지·드라이버를 기록합니다.

[다운로더](https://github.com/kushal2000/play2perfect/blob/f67ef457e0929c3d0a87f597fbdf8ce583b9432b/download_checkpoints.py)는
Hugging Face의 `Kushal20/play2perfect-checkpoints`에서 필요한 과제만 받을 수 있습니다.
코드에 가중치 revision 고정이 없으므로 실제 다운로드 시 HF revision과 파일 SHA-256을 추가로 남깁니다.
우선 KUKA의 `tight_insertion` 하나를 대상으로 삼고, 전체 학습이나 모든 가중치 다운로드는 뒤로 미룹니다.
파일 접근·로드·재생·영상 저장은 모두 다음 실행 단계의 확인 항목입니다.
Flexiv 가중치는 README상 학습 중 snapshot이 포함되어 원본 결과와 동등하다고 가정하지 않습니다.

[평가 코드](https://github.com/kushal2000/play2perfect/blob/f67ef457e0929c3d0a87f597fbdf8ce583b9432b/eval_offline.py)는
짧게 종료된 불안정 초기 상태를 제외한 첫 episode들을 집계합니다.
ECC 평가에서는 이 분모를 그대로 사용하지 않고 전체 시도·유효 파지·성공 수를 모두 기록합니다.
원본 지표를 재현하는 표와 ECC의 전체 공정 지표는 분리합니다.

## 3. 단계 사이 상태 분포: Sequential Dexterity

[논문 v2](https://arxiv.org/html/2309.00987v2)의 4장은 앞 정책의 종료 상태를 다음 정책 학습에 쓰고,
다음 단계의 실행 가능성을 앞 정책 개선에 반영하는 접근을 제시합니다.
ECC에서도 각 기술을 독립 reset에서 성공시킨 뒤 연결하면 상태 분포가 달라질 수 있습니다.
따라서 손안 정책이 실제로 만든 상태에서 공통 삽입 제어기를 평가하는 설계가 필요합니다.

다만 [저자 프로젝트](https://sequential-dexterity.github.io/)는 실물 삽입에서
공중 정렬 뒤 하강 압입을 스크립트로 수행했다고 명시합니다.
전체 정밀 삽입을 학습으로 해결한 근거로 소개하지 않습니다.
공식 코드 실행 가능성은 이번에 검증하지 않았습니다.

ECC 적용은 작은 단계부터 제안합니다. 먼저 실제 handoff 상태와 공정 성공 label을 모읍니다.
단순 거리 기준과 성공 여부가 자주 어긋날 때만 삽입 가능성 예측기를 검토합니다.
할인 누적 보상을 예측하는 critic 값은 보정 없이 성공 확률로 해석하지 않습니다.
label·데이터 분리 계약은 [파일럿 프로토콜](pilot-protocol.md)에 정의합니다.

## 4. 물리 유효성과 경쟁 해법

[IndustReal v1](https://arxiv.org/html/2305.17110v1)의 SAPU와 SDF 기반 정렬은
접촉 시뮬레이션의 관통을 보상으로 악용하지 못하게 하는 참고입니다.
기존 Isaac Gym/Franka 구성을 HX5·Blackwell 실행법으로 취급하지 않습니다.
ECC 적용에서는 침투 허용치·충돌 근사·접촉 오차를 별도로 측정합니다.
학습 중 잘못된 상태를 필터링하더라도 평가의 물리 실패를 분모에서 지우지 않습니다.

[RL critic 기반 파지 선택 논문](https://arxiv.org/html/2505.13253v1)은
주어진 파지를 조작하는 대신 유리한 초기 파지를 고르는 경쟁 해법의 근거입니다.
그 orientation 성공 공차를 지그 공차로 쓰지 않습니다.
동일 물체에 대해 파지 후보 수와 탐색 시간을 제한하고,
초기 파지 선택과 손안 조정의 효과를 분리하는 비교가 필요합니다.

[Assembling Two Parts in One Hand](https://arxiv.org/html/2609.10137v1)는
한 손 안에서 두 물체를 조립하는 연구입니다.
이번 목표인 단일 ECC와 외부 지그에는 추가 자유도와 문제가 생기므로 첫 재현 후보에서는 제외합니다.
이 논문은 초록·서론 수준으로 범위만 확인했으며 세부 방법·재현성을 평가하지 않았습니다.

## 5. 조사 범위와 확인 수준

웹의 논문·저자 페이지·공식 GitHub와 arXiv API를 함께 사용했습니다.
사용 가능한 로컬 논문 라이브러리나 Zotero 검색 결과는 없었습니다.
관련 문헌 전체를 빠짐없이 조사한 체계적 문헌고찰은 아닙니다.
arXiv API로 아래 6편의 ID와 제목을 대조했습니다. **서지 6/6 일치는 주장이나 재현의 검증이 아닙니다.**

| 논문 | arXiv ID | 이번에 읽은 범위 |
| --- | --- | --- |
| Learning In-Hand Object Reaching to General 6D Poses | 2609.13761 | 기존 본문 점검 + 공식 코드·새 물체 문서 |
| Play2Perfect: What Matters in Dexterous Play Pretraining for Precise Assembly? | 2606.26428 | v4 방법·실험·부록, 공식 설치·다운로드·평가 코드 |
| Sequential Dexterity: Chaining Dexterous Policies for Long-Horizon Manipulation | 2309.00987 | v2 단계 연결 방법, 저자 실물 데모 설명 |
| IndustReal: Transferring Contact-Rich Assembly Tasks from Simulation to Reality | 2305.17110 | v1 SAPU·SDF·curriculum 절 |
| Composing Dextrous Grasping and In-hand Manipulation via Scoring with a Reinforcement Learning Critic | 2505.13253 | v1 파지 선택 방법·평가 조건 |
| Assembling Two Parts in One Hand | 2609.10137 | v1 초록·서론, 범위 제외 판단 |

POISE 코드 확인 revision은
[`abc09601154bf36fc407582e3e5706fb862a3415`](https://github.com/junxiaolin/Poise/tree/abc09601154bf36fc407582e3e5706fb862a3415)입니다.
논문 링크는 읽은 버전을 고정했고 코드는 위 revision을 기준으로 합니다.
가중치·데이터·추가 파지 생성 도구의 이용 조건과 실행 호환성은 채택 전에 각각 확인해야 합니다.

이미 pose 사전학습→조립, 정책 연결, critic 파지 선택 연구가 존재합니다.
따라서 단순 조합이나 ECC 적용만으로 신규성을 주장하지 않습니다.
우선 팔·정렬대·초기 파지 선택으로 남는 실패를 측정하고,
지그 간섭을 고려한 손안 조정이 그 실패를 줄이는지 확인하는 것이 이번 연구의 다음 질문입니다.
