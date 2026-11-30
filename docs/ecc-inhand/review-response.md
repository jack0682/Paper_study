# PR #7 리뷰 반영 기록

[문서 목록](README.md). 2026-12-01 기준으로 인라인 코멘트 11개와 종합 리뷰의 3개 항목을 정리했습니다.
문서 변경은 검증 계획의 구체화이며 시뮬레이션 구현·학습·성능 검증 완료를 뜻하지 않습니다.
리뷰 스레드의 해결 여부는 리뷰어 판단에 남겨 둡니다.

## 코멘트별 변경

| 리뷰 항목 | 반영한 내용 | 문서·확인 상태 |
| --- | --- | --- |
| [과거 인핸드 실패와 파지 기하](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928355) | 과거 시도 이력, 손끝/접촉면 간섭, 학습 전 접촉 진단 추가. 크기만을 실패 원인으로 단정하지 않음 | [기존 구현](environment-and-code.md), [작업 정의](task-and-scenario.md). 과거 결과는 리뷰어 보고; 원시 기록 미확보 |
| [기존 정렬대 공정](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928369) | 편심 기준·공차 계약을 확인하고 놓기→정렬→재파지→삽입의 시간·실패를 포함한 기본선 추가 | [작업 정의](task-and-scenario.md), [연구 방향](research-direction.md). 기준값·공정 모델 검증은 남은 작업 |
| [팔만으로 가능한 비율](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928379) | 학습 전 고정 파지에서 IK·경로·접촉 평가. 미해결 비율을 인핸드 필수 비율로 해석하지 않음 | [실험 설계](experiment-options.md), [장면 구축](isaac-scene-plan.md). 측정 계획 |
| [확대와 간극·턱 스트로크](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928389) | 상사 확대와 절대 간극 유지 조건 분리, 턱 스트로크 독립 파라미터화. 각도 여유와 위치 여유 구별 | [작업 정의](task-and-scenario.md). 기하 관계 설명; 실제 접촉 시험 미실행 |
| [ECC 크기 비교](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928396) | ECC14 원본·2배·실물 ECC17을 같은 절차로 비교. ECC17은 순수 scale 변경이 아님을 명시 | [실험 설계](experiment-options.md). 비교 계획 |
| [질량·토크·부품 오인식](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928402) | 레버암과 관절 접촉 토크 검사, 관성 일관성, 질량과 독립인 part type ID 및 reset/복제 검사 추가 | [작업 정의](task-and-scenario.md). 질량 매칭 소스 확인; ID 수정과 정격 검증 미실행 |
| [critic 기반 초기 파지 선택](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928407) | 후속 조작에 유리한 후보 선택을 핵심으로 설명. 논문 성공 공차와 삽입 공차 구분, 실행 패키지 검증 상태 명시 | [문헌](literature.md). 원문 확인; 공식 코드·가중치 검증 미완료 |
| [기존 teacher–student 기반](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928410) | 새 틀 구현을 전제하지 않고 관측·정규화·checkpoint 호환성을 확인해 재사용 검토 | [기존 구현](environment-and-code.md), [문헌](literature.md). 구성 소스 확인; 과거 학습 성능은 리뷰어 보고 |
| [같은 seed의 평가 변동](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928421) | 고정 checkpoint/초기 상태의 독립 프로세스 반복, 평균·분산·범위 보고, 학습 seed 분산과 구별 | [실험 설계](experiment-options.md). 반복 평가 계획; 변동폭 미측정 |
| [균등 SO(3) 표본](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928426) | x/y 회전 조합을 균등 분포로 부르지 않음. 공식 random_orientation, quaternion 규약·분포 검사, 필터 후 분포 구별 | [실험 설계](experiment-options.md). v2.3.0 공식 소스 확인; 설치 버전 대조·표본 검사는 남은 작업 |
| [로컬 학습과 별도 렌더링](https://github.com/jack0682/Paper_study/pull/7#discussion_r4738928430) | Coder 복구 의존 제거, 기존 로컬 headless 검사 우선. 상태 재생과 새 물리 rollout을 구별하고 버전·판정 원본 기록 | [실행 기반](environment-setup-plan.md). 환경 정상/장애는 리뷰어 보고; 직접 실행 미검증 |
| [공개 범위](https://github.com/jack0682/Paper_study/pull/7#pullrequestreview-6111870858) | 내부 코드 경로·설비 치수표·배포 구성·개인 평가 맥락 제거, 공개 문서를 기능·변수·검증 계약 중심으로 변경 | 문서 전체. 아래의 공개 범위 한계 적용 |
| [PR 본문 템플릿](https://github.com/jack0682/Paper_study/pull/7#pullrequestreview-6111870858) | PR 설명을 연구 질문·변경 내용·검사와 미검증 범위·후속 확인 요청으로 교체 | PR 메타데이터에서 관리 |
| [이동한 소스 경로](https://github.com/jack0682/Paper_study/pull/7#pullrequestreview-6111870858) | 로컬 확인 revision과 리뷰어 대조 revision을 구별하고 경로 대신 기능별 확인 범위를 기록 | [기존 구현](environment-and-code.md). 두 revision이 동일하다고 가정하지 않음 |

## 판단이 달라진 지점

우선순위는 **로컬 단일 셀 검사 → 자산·파지·지그 진단 → 팔/정렬대 기본선 → 필요시 인핸드 학습**입니다.
2배 확대는 유효한 시작 조건이지만 성공이나 실패 원인에 대한 증거는 아닙니다.
팔 경로 탐색 실패, 질량 조정, 초기 파지 선택, 간극 증가를 인핸드 정책의 성능 향상과 혼동하지 않습니다.

정확한 공정 공차, 구동기 정격, 과거 학습 로그와 checkpoint, 선택 환경의 실행 가능 여부는 추가 확인 대상입니다.
원시 자료를 확보하지 못한 항목은 리뷰어 보고로 남기며 독립 검증 완료로 표시하지 않습니다.

## 공개 범위와 변경 이력

현재 문서에서 내부 세부 정보를 제거한 것이 과거 Git 이력이나 PR 코멘트의 삭제를 뜻하지 않습니다.
이번 작업은 이력을 재작성하거나 리뷰 코멘트를 삭제하지 않습니다.
접근 제한된 근거와 실행 명세는 비공개 기록에서 관리하고 공개 문서에는 검증에 필요한 역할·가정·상태를 남깁니다.
