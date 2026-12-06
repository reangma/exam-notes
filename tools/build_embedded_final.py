#-*-coding:utf-8-*-
"""
임베디드IoT프로그래밍/기말/final/  →  content/embedded/90-final-code.md, 91-final-notes.md

    python tools/build_embedded_final.py   # final/ 을 고친 뒤
    python build.py                        # HTML 빌드

final/ 은 라즈베리파이 ~/final 과 같은 내용(API 키 자리만 placeholder).
공개 페이지에 키·이름·학번이 들어가지 않도록 마지막에 검사한다.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "임베디드IoT프로그래밍" / "기말" / "final"
NOTES = ROOT / "임베디드IoT프로그래밍" / "기말" / "임베디드_기말_주요함수_정리.py"
OUT_CODE = ROOT / "content" / "embedded" / "90-final-code.md"
OUT_NOTES = ROOT / "content" / "embedded" / "91-final-notes.md"

FOLDERS = [
    ("01_flask_basic", "Flask 라우팅: 고정 URL, <var>, 쿼리스트링"),
    ("02_flask_html", "Flask + HTML: templates/static, fetch 버튼, Jinja for"),
    ("03_flask_sensor", "Flask + 센서: 버튼, PWM, 초음파, ADC, 대시보드, 토글, OLED"),
    ("04_mqtt", "MQTT: paho pub/sub, Flask ↔ NodeMCU, 버튼 ↔ LED"),
    ("05_api", "기상청 초단기실황 API (T1H / WSD / REH)"),
    ("06_process_cron", "백그라운드 실행, ps/kill, cron / rc.local"),
    ("07_arduino", "NodeMCU(ESP8266) 아두이노 스케치"),
    ("10_sensor", "중간 범위 GPIO 센서"),
    ("20_past_exam", "기출: Lec7·Lec10 퀴즈, 중간고사 3문항"),
]
LANG = {".py": "python", ".ino": "arduino", ".html": "html", ".css": "css", ".sh": "bash"}
FIELDS = ["기능", "핀", "URL", "토픽", "키워드", "실행", "업로드", "메모"]
PLACEHOLDER = "여기에_일반인증키(Encoding)_붙여넣기"


def anchor(rel: str) -> str:
    return "f-" + re.sub(r"[^0-9A-Za-z]+", "-", rel).strip("-").lower()


def fence(text: str, lang: str) -> str:
    return f"````{lang}\n{text.rstrip()}\n````\n"


def esc(s: str) -> str:
    return s.replace("|", "\\|").replace("<", "&lt;").replace(">", "&gt;")


def header_fields(text: str) -> dict:
    out = {}
    for line in text.splitlines()[:9]:
        m = re.match(r"^(?:#|//)\s*(\S+?):\s*(.*)$", line)
        if m and m.group(1) in FIELDS and m.group(1) not in out:
            out[m.group(1)] = m.group(2).strip()
    return out


def code_files(folder: Path):
    """폴더 안의 .py/.ino (templates/static 제외), 정렬."""
    files = []
    for p in sorted(folder.rglob("*")):
        if p.suffix not in (".py", ".ino") or "__pycache__" in p.parts:
            continue
        if {"templates", "static"} & set(p.relative_to(folder).parts):
            continue
        files.append(p)
    return files


def asset_files(folder: Path):
    return [p for p in sorted(folder.rglob("*"))
            if p.is_file() and {"templates", "static"} & set(p.relative_to(folder).parts)]


def file_section(p: Path) -> str:
    rel = p.relative_to(SRC).as_posix()
    text = p.read_text(encoding="utf-8")
    f = header_fields(text)
    s = [f"### {p.name} {{#{anchor(rel)}}}\n", f"`~/final/{rel}`\n"]
    rows = [(k, f[k]) for k in FIELDS if f.get(k) and f[k] != "-"]
    if rows:
        s.append("| 항목 | 내용 |\n|---|---|")
        s += [f"| **{k}** | {esc(v)} |" for k, v in rows]
        s.append("")
    s.append(fence(text, LANG[p.suffix]))
    return "\n".join(s)


def resolve(path_token: str):
    """INDEX 의 경로 표기 → 대표 파일 상대경로."""
    p = SRC / path_token.rstrip("/")
    if p.is_file():
        return p.relative_to(SRC).as_posix()
    if p.is_dir():
        fs = code_files(p)
        if fs:
            return fs[0].relative_to(SRC).as_posix()
    return None


def index_table(index_text: str) -> str:
    """00_INDEX.py 의 '3. 문제 키워드 → 파일' 부분을 링크 표로."""
    part = index_text.split("── 3.")[1].split("── 4.")[0]
    out, rows = [], []

    def flush():
        if rows:
            out.append("| 문제 키워드 | 파일 |\n|---|---|")
            out.extend(rows)
            out.append("")
            rows.clear()

    for line in part.splitlines():
        m = re.match(r"^#\s+\[(.+?)\]\s*(.*)$", line)
        if m:
            flush()
            out.append(f"**{m.group(1)}** {esc(m.group(2))}\n")
            continue
        m = re.match(r"^#\s+(.+?)\s+\.{3,}\s+(\S+)\s*(.*)$", line)
        if m:
            label, token, extra = m.groups()
            target = resolve(token)
            if target:
                rows.append(f"| {esc(label)} | [`{token}`](#{anchor(target)}) {esc(extra)} |")
            else:
                rows.append(f"| {esc(label)} | `{(token + ' ' + extra).strip()}` |")
    flush()
    return "\n".join(out)


def build_code_page() -> str:
    index_text = (SRC / "00_INDEX.py").read_text(encoding="utf-8")
    md = [
        "# 기말 코드 전체 (~/final)\n",
        "라즈베리파이 `~/final` 에 넣어 둔 코드 전부를 한 페이지로 모았습니다. "
        "시험장에서는 Pi 터미널에서 `cat ~/final/00_INDEX.py | less` 로 시작합니다. "
        "API 키는 이 페이지에선 `" + PLACEHOLDER + "` 로 비워 두었고, Pi 에는 채워져 있습니다.\n",
        "````sh\ncd ~/final\ncat 00_INDEX.py | less       # 문제 키워드 → 파일 지도\n"
        "head -n 6 */*.py             # 모든 파일의 기능/핀/URL/키워드\n"
        "grep -rl \"초음파\" .           # 단어로 파일 찾기\n"
        "~/final/py 파일.py            # 모든 모듈이 깔린 파이썬으로 실행\n````\n",
        "## 문제 키워드 → 파일\n",
        index_table(index_text),
        "## 폴더 목록\n",
        "| 폴더 | 내용 |\n|---|---|",
    ]
    md += [f"| [`{d}/`](#{anchor(d)}) | {esc(t)} |" for d, t in FOLDERS]
    md += ["| [`snippets.py`](#f-snippets-py) | 함수 조각 모음 (실행하지 않음) |",
           "| [`00_INDEX.py`](#f-00-index-py) | 시험 때 먼저 여는 지도 (원문) |", ""]

    for d, title in FOLDERS:
        folder = SRC / d
        md.append(f"## {d} — {title} {{#{anchor(d)}}}\n")
        for p in code_files(folder):
            md.append(file_section(p))
        assets = asset_files(folder)
        if assets:
            md.append(f"#### {d} 의 templates / static\n")
            md.append("Flask 파일과 **같은 폴더**에 두어야 `render_template` 이 찾습니다 (`cp -r templates static 답안폴더/`).\n")
            for a in assets:
                rel = a.relative_to(SRC).as_posix()
                md.append(f"**`{rel}`**\n")
                md.append(fence(a.read_text(encoding="utf-8"), LANG.get(a.suffix, "text")))

    md.append("## snippets.py — 조각 모음 {#f-snippets-py}\n")
    md.append(fence((SRC / "snippets.py").read_text(encoding="utf-8"), "python"))
    md.append("## 00_INDEX.py — 원문 {#f-00-index-py}\n")
    md.append(fence(index_text, "python"))
    md.append("## 실행 도우미\n")
    for name, lang in (("py", "sh"), ("_put_key.sh", "sh")):
        md.append(f"**`~/final/{name}`**\n")
        md.append(fence((SRC / name).read_text(encoding="utf-8"), lang))
    return "\n".join(md)


def build_notes_page() -> str:
    return "\n".join([
        "# 기말 주요함수 정리 노트\n",
        "[기말 코드 전체](90-final-code.html)의 `01`~`06` 폴더는 이 노트의 `ex_*` 함수에서 자동으로 만든 것입니다. "
        "Pi 에서는 `~/final/99_notes_정리.py` 로 같은 파일을 볼 수 있습니다.\n",
        fence(NOTES.read_text(encoding="utf-8"), "python"),
    ])


def check(text: str, name: str):
    bad = [w for w in ("박세민", "202221048") if w in text]
    keys = re.findall(r"encoded_key\s*=\s*['\"]([^'\"]+)['\"]", text)
    bad += [k for k in keys if k != PLACEHOLDER and "service_key" not in k]
    if bad:
        sys.exit(f"{name}: 공개하면 안 되는 내용 발견 → {bad}")


if __name__ == "__main__":
    for out, text in ((OUT_CODE, build_code_page()), (OUT_NOTES, build_notes_page())):
        check(text, out.name)
        out.write_text(text, encoding="utf-8")
        print("생성:", out.relative_to(ROOT), f"({text.count(chr(10))} 줄)")
