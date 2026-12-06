#-*-coding:utf-8-*-
# 기능: 날씨 버튼 페이지: 기온/풍속/습도 버튼 → fetch → #result (Lec10 퀴즈형, 최신 base_time 자동)
# 핀:   -
# URL:  /  /temp  /wind  /humi
# 키워드: 날씨 버튼 기온 풍속 습도 T1H WSD REH fetch 최신 base_time 10분 resultCode 00 퀴즈
# 실행: ~/final/py 03_weather_buttons.py   (종료 Ctrl+C)   템플릿: weather.html, style.css
# (정리 파일의 ex_v7_weather_buttons 에서 자동 생성)

from flask import Flask, render_template
import requests
import json
from urllib.parse import unquote
from datetime import datetime, timedelta

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'   # 일반 인증키(Encoding) — Pi 에선 _put_key.sh 가 채워 둠
decoded_key = unquote(encoded_key)

app = Flask(__name__)

def get_latest_items():
    # 자료가 아직 안 올라온 시각이면 resultCode 가 '00' 이 아님 → 10분씩 과거로 가며 재시도
    now = datetime.now()
    for minus in range(0, 60, 10):
        base = now - timedelta(minutes=minus)
        params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000',
                  'dataType': 'JSON', 'base_date': base.strftime("%Y%m%d"),
                  'base_time': base.strftime("%H%M"), 'nx': '63', 'ny': '110'}
        response = requests.get(url, params=params)
        if 200 <= response.status_code < 300:
            r_dict = json.loads(response.text)
            if r_dict['response']['header']['resultCode'] == '00':
                return r_dict["response"]["body"]["items"]["item"]
    return []

def find(category):
    for item in get_latest_items():
        if item.get("category") == category:
            return item
    return None                                  # 못 찾으면 None → 아래에서 "fail"

@app.route("/")
def home():
    return render_template("weather.html")

@app.route("/temp")
def temp():
    r = find("T1H")
    if r is None:
        return "fail"
    return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Temperature (C):{r['obsrValue']}"

@app.route("/wind")
def wind():
    r = find("WSD")
    if r is None:
        return "fail"
    return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Wind Speed (m/s):{r['obsrValue']}"

@app.route("/humi")
def humi():
    r = find("REH")
    if r is None:
        return "fail"
    return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Humidity (%):{r['obsrValue']}"

app.run(host="0.0.0.0")
