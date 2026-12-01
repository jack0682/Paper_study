# Coder에서 Isaac Sim 5.1 이미지 빌드하기

Dockerfile은 Git에서 관리하고, Coder에서는 저장소를 받아 빌드하고 실행합니다.
공식 `nvcr.io/nvidia/isaac-sim:5.1.0`에 Git과 SSH 클라이언트를 추가한 Coder용 이미지입니다.
`isaac-sim-tutorial:5.1.0-webrtc`는 전체 레지스트리 주소와 내용이 확인되지 않아 사용하지 않습니다.
5.1.0은 요청한 버전에 맞춘 선택이며, 현재 공식 문서에서는 지원이 종료된 버전으로 표시됩니다.

## 빌드 전 조건

이미지 빌드 자체는 GPU가 필요하지 않습니다. Coder에서 `docker info`가 성공하는 Docker CLI와
빌더가 필요합니다. 현재 PyTorch 워크스페이스에는 Docker CLI/소켓이 없고,
사용자 네임스페이스의 마운트 작업도 거부되어 관리자 설정이 먼저 필요합니다.
관리자에게 이 워크스페이스에 사용할 Docker 빌더를 제공해 달라고 요청합니다.

빌드가 끝나도 현재 PyTorch 컨테이너의 이미지가 자동으로 바뀌지는 않습니다.
완성된 이미지를 Coder 이미지로 적용하고 워크스페이스를 다시 시작해야 합니다.
이미지 적용 후에는 Isaac Sim이 Coder 컨테이너 안에 있으므로 내부 Docker가 필요하지 않습니다.

## Coder 내부에서 빌드

최초 한 번 저장소를 받습니다. 이미 있다면 해당 폴더에서 작업 브랜치를 체크아웃하고
`git pull --ff-only`를 실행합니다. 소스 수정은 개발 환경에서 커밋한 뒤 가져옵니다.

```sh
mkdir -p ~/ros2_ws
cd ~/ros2_ws
git clone --branch codex/isaac-sim-docker https://github.com/jack0682/Paper_study.git
cd Paper_study
bash scripts/build-isaac-sim.sh
```

기본 이미지 이름은 `paper-study-isaac-sim:5.1.0-coder`입니다.
빌더가 접근 가능한 레지스트리를 사용할 때는 전체 주소를 지정합니다.
인증정보는 Git에 저장하지 않습니다.

```sh
export ISAAC_SIM_IMAGE=REGISTRY/NAMESPACE/isaac-sim:5.1.0-coder
bash scripts/build-isaac-sim.sh
docker push "$ISAAC_SIM_IMAGE"
```

레지스트리가 없다면 이미지를 파일로 내보내 관리자에게 전달할 수 있습니다.
관리자는 이 파일을 실제 Coder 노드의 컨테이너 런타임에 가져와야 합니다.
워크스페이스 내부 Docker에 있는 이미지가 Kubernetes 노드에 자동으로 공유되지는 않습니다.
이 방식은 템플릿의 `imagePullPolicy`를 `IfNotPresent` 또는 `Never`로 설정해야 합니다.
스케줄링 가능한 모든 노드에 이미지를 가져오거나, 이미지를 가져온 노드로 스케줄링을 제한합니다.

```sh
docker save -o "$HOME/isaac-sim-5.1.0-coder.tar" paper-study-isaac-sim:5.1.0-coder
```

## 관리자 적용 설정

기존 Coder 에이전트 시작 명령과 영구 홈 볼륨은 유지하며 다음 항목을 맞춥니다.

| 항목 | 값 |
| --- | --- |
| 이미지 | 빌드한 이미지의 전체 주소 또는 노드에 가져온 태그 |
| 컨테이너 `runAsUser` / `runAsGroup` | `1234` / `1234` |
| Pod `fsGroup` | `1234`; 기존 홈 볼륨도 이 사용자가 쓸 수 있어야 함 |
| `HOME` / 홈 볼륨 경로 | `/home/coder` |
| `NVIDIA_DRIVER_CAPABILITIES` | `all` — Pod 생성 시 지정 |
| GPU | 그래픽을 지원하는 전체 RTX PRO 6000, 현재 MIG Disabled 유지 |
| 네트워크 | 클라이언트에서 도달 가능한 TCP 49100, UDP 47998 |

이미지의 기본 UID/GID는 공식 Isaac Sim 사용자와 같은 1234입니다.
기존 템플릿이 UID 1000을 강제하면 `/isaac-sim` 접근 오류가 다시 발생할 수 있습니다.
`fsGroup`의 실제 볼륨 권한 반영은 스토리지 드라이버에 따라 다르므로 아래 쓰기 검사를 수행합니다.
`fsGroup`은 파일 소유 UID를 변경하지 않습니다. 관리자에게 기존 개인 홈 볼륨의
UID 1000 소유 파일과 저장소를 UID/GID 1234로 이관하도록 요청합니다.
공유 볼륨 전체의 소유권을 변경하지 말고 해당 사용자의 홈 범위만 처리합니다.
이관 후 Git 검사까지 수행해야 기존 저장소의 `dubious ownership` 오류를 확인할 수 있습니다.
노드의 NVIDIA Container Toolkit이 그래픽 드라이버 라이브러리를 주입해야 합니다.
접속한 셸에서 환경변수만 바꾸는 것으로 누락된 드라이버 마운트를 복구할 수는 없습니다.
Coder의 HTTP 프록시만으로 UDP 영상 연결이 되는 것으로 가정하지 않습니다.

## 적용 후 확인과 실행

```sh
id
getent passwd "$(id -u)"
git --version
git -C "$HOME/ros2_ws/Paper_study" status --short
test -x /isaac-sim/runheadless.sh
touch "$HOME/.isaac-write-test" && rm "$HOME/.isaac-write-test"
nvidia-smi
```

[NVIDIA 이용약관](https://docs.isaacsim.omniverse.nvidia.com/5.1.0/installation/install_container.html)을
확인하고 동의한 환경에서 다음을 실행합니다. 개인정보 수집 동의 변수는 자동으로 설정하지 않습니다.

```sh
export ACCEPT_EULA=Y
cd /isaac-sim
./isaac-sim.compatibility_check.sh --/app/quitAfter=10 --no-window
```

종료 코드뿐 아니라 출력의 `System checking result: PASSED`를 확인합니다.
이어 클라이언트에서 도달 가능한 서버 주소를 지정하고 실행합니다.
에셋을 받기 위한 외부 네트워크 연결과 첫 실행의 셰이더 컴파일 시간이 필요합니다.

```sh
export ISAAC_SIM_STREAM_IP=REACHABLE_SERVER_IP
./runheadless.sh -v \
  --/app/livestream/publicEndpointAddress="$ISAAC_SIM_STREAM_IP" \
  --/app/livestream/port=49100
```

`Isaac Sim Full Streaming App is loaded.`가 나온 뒤 Isaac Sim WebRTC Streaming Client로 접속합니다.
최종 확인은 클라이언트에서 화면이 표시되고 씬을 조작할 수 있는지까지 포함합니다.
현재는 이미지 빌드와 GPU 실행을 완료한 상태가 아닙니다.

## 근거

- [공식 5.1 컨테이너 설치](https://docs.isaacsim.omniverse.nvidia.com/5.1.0/installation/install_container.html)
- [공식 WebRTC 연결 안내](https://docs.isaacsim.omniverse.nvidia.com/5.1.0/installation/manual_livestream_clients.html)
- [Docker rootless 요구 조건](https://docs.docker.com/engine/security/rootless/)
