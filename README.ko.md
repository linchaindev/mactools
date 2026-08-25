# mactools

> 윈도우 쓰던 손에 맞춘 macOS 커맨드라인 도구 모음

[English](README.md) · **한국어**

맥으로 넘어오면 늘 같은 벽에 부딪힙니다. `ipconfig` 를 쳤는데 없습니다.
찾아보니 `ifconfig` 인데 출력이 기대한 것과 딴판입니다. 게이트웨이는 또 엉뚱한
곳(`route -n get default`)에 있고, 공인 IP는 따로 찾아야 합니다.
어려운 건 하나도 없습니다. **알아내기까지가 귀찮을 뿐입니다.**

`mactools` 는 그 귀찮음을 없앱니다. 이미 손에 익은 이름과 감각 그대로,
정작 필요한 정보를 한 화면에 보여주는 짧은 CLI 도구들입니다.

```
$ ipkonfig

인터페이스 en0 (Wi-Fi)
  IPv4         192.168.219.116
  서브넷       255.255.255.0
  게이트웨이   192.168.219.1
  MAC          0a:d7:18:f3:ca:b9
  IPv6         2406:5900:1165:4899:b5:9643:dbc4:efc0
  DNS          192.168.219.1, 1.1.1.1
  SSID         MyWiFi

외부
  공인 IP      122.42.3.178
```

---

## 요구사항

- macOS (애플 실리콘 / 인텔 모두)
- 그 외에는 없습니다. Homebrew도, 런타임도, 의존성 설치도 필요 없습니다.
  모든 도구가 macOS 기본 내장 명령만 씁니다.

---

## 설치

### 방법 1 — 한 줄 설치 (권장)

`~/.mactools` 에 받아서 바로 설치합니다.

```bash
git clone https://github.com/linchaindev/mactools.git ~/.mactools && ~/.mactools/install.sh
```

### 방법 2 — 원하는 위치에 클론

```bash
git clone https://github.com/linchaindev/mactools.git
cd mactools
./install.sh
```

어느 쪽이든 설치 스크립트가 `bin/` 안의 도구들을 `~/.local/bin` 에 심볼릭 링크로 겁니다.
**클론한 폴더는 지우지 마세요.** 링크가 그 폴더를 가리키고 있어서, 지우면 명령이 동작하지 않습니다.

### 설치 위치 바꾸기

```bash
MACTOOLS_PREFIX=/usr/local/bin ./install.sh
```

`/usr/local/bin` 은 환경에 따라 `sudo` 가 필요할 수 있습니다.
기본값인 `~/.local/bin` 은 `sudo` 가 절대 필요 없어서 기본으로 삼았습니다.

### PATH 설정이 안 되어 있다면

설치 스크립트가 알아서 확인하고, `~/.local/bin` 이 `PATH` 에 없으면
실행할 명령을 그대로 출력해 줍니다. 이런 형태입니다.

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
```

(macOS 기본 셸은 zsh 입니다. bash 를 쓴다면 `~/.bash_profile` 에 넣으세요.)

### 확인

```bash
which ipkonfig     # => /Users/사용자명/.local/bin/ipkonfig
ipkonfig
```

### 업데이트

```bash
cd ~/.mactools && git pull
```

이게 전부입니다. 심볼릭 링크가 이미 저장소를 가리키고 있어서, 새 도구는 바로 쓸 수 있고
기존 도구도 자동으로 갱신됩니다. 다시 설치할 필요가 없습니다.

### 제거

```bash
~/.mactools/install.sh --uninstall
rm -rf ~/.mactools
```

이 설치 스크립트가 만든 심볼릭 링크만 지웁니다.
같은 이름으로 직접 만들어 둔 파일이 있다면 건드리지 않습니다.

---

## 도구 목록

| 명령 | 하는 일 | 윈도우로 치면 |
|------|---------|---------------|
| `ipkonfig` | 인터페이스 · 사설 IP · 서브넷 · 게이트웨이 · MAC · IPv6 · DNS · Wi-Fi SSID · 공인 IP 를 한 화면에 | `ipconfig /all` + 공인 IP 조회 |

> 도구는 계속 추가됩니다. 필요한 게 있으면 [이슈](https://github.com/linchaindev/mactools/issues)로 남겨주세요.

### `ipkonfig`

트래픽이 실제로 빠져나가는 인터페이스 하나(기본 라우팅 경로)를 골라서 그것만 보여줍니다.
`ifconfig` 처럼 쓰지도 않는 가상 인터페이스까지 전부 쏟아내지 않습니다.

공인 IP는 `api.ipify.org` 에서 조회하고, 실패하면 `ifconfig.me` 로 넘어갑니다.
타임아웃은 5초입니다. 오프라인이어도 멈추지 않고, 로컬 정보까지는 정상적으로 나옵니다.

```
ipkonfig        # 전체 출력
ipkonfig -n     # 공인 IP 조회 생략 (오프라인이거나 즉시 결과가 필요할 때)
ipkonfig -h     # 도움말
```

라벨 언어는 `LANG` 을 따라갑니다. `ko` 로 시작하면 한국어, 아니면 영어입니다.
`IPKONFIG_LANG=en ipkonfig` / `IPKONFIG_LANG=ko ipkonfig` 로 강제할 수 있습니다.

파이프로 넘기면 색상 코드를 빼기 때문에 `ipkonfig | grep MAC` 같은 조합도 그대로 됩니다.

---

## 설계 원칙

- **의존성 0** — macOS 내장 도구(`route` · `ipconfig` · `ifconfig` · `scutil` · `networksetup`)만 씁니다.
- **읽기 전용** — 보기만 하고 건드리지 않습니다. 시스템 설정이 바뀌는 일은 없습니다.
- **한 화면** — 스크롤 없이 필요한 것만. 빠짐없이 보여주는 건 원래 명령어들이 이미 잘합니다.
- **짧게** — 도구 하나는 처음부터 끝까지 읽을 수 있는 셸 스크립트입니다. `bin/` 을 직접 열어보세요.

---

## 기여

새 도구를 추가하려면 `bin/` 에 실행 가능한 스크립트를 하나 넣고 위 표에 한 줄 추가하면 됩니다.
셸 스크립트를 선호하지만 내장 런타임(`python3` 등)이라면 언어는 자유입니다.
다만 사용자에게 설치 단계를 추가로 요구하지는 마세요.

## 라이선스

MIT — [LICENSE](LICENSE) 참고
