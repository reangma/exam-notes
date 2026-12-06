#-*-coding:utf-8-*-
# 기능: [Lec10 퀴즈] 날씨 API: 버튼 2개(기온/풍속) → fetch('/temp'), fetch('/wind') → #result, 최신 base_time 10분씩 재시도
# 핀:   -
# URL:  /  /temp  /wind
# 키워드: 퀴즈 날씨 기온 풍속 T1H WSD fetch 버튼 base_time 10분 resultCode
# 실행: ~/final/py lec10_quiz_weather.py   (종료 Ctrl+C)
# 메모: URL: /  /temp  /wind   (Pi 에선 _put_key.sh 가 인증키 채움)
# (원본: ~/10_quiz/*_lec10_quiz.py)

from flask import Flask, request
from flask import render_template
import requests
from urllib.parse import unquote
import json

from pprint import pprint

from datetime import datetime, timedelta

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기' # 일반 인증키(encoding)
decoded_key = unquote(encoded_key)

app = Flask(__name__)

def get_latest_items():
    now = datetime.now()
    for minus in range(0, 60, 10):
        base = now - timedelta(minutes=minus)
        params = {'serviceKey' : decoded_key, 'pageNo' : '1', 'numOfRows' : '1000', 'dataType' : 'JSON', 'base_date' : base.strftime("%Y%m%d"),
'base_time' : base.strftime("%H%M"), 'nx' : '63', 'ny' : '110' }
        response = requests.get(url, params=params)
        if (response.status_code >= 200) and (response.status_code < 300) :
            r_dict = json.loads(response.text)
            if r_dict['response']['header']['resultCode'] == '00':
                return r_dict["response"]["body"]["items"]["item"]
    return []

@app.route("/")
def home():
    return render_template("index.html") 


@app.route("/temp")
def temp():
    try:
        for item in get_latest_items():
            if(item.get("category") == "T1H"):
                result = item
                break

        return f"Date:{result['baseDate']}, Time:{result['baseTime']}, Temperture (C):{result['obsrValue']}"

    except Exception as e:
        print(e)
        return "fail"


@app.route("/wind")
def wind_speed():
    try:
        for item in get_latest_items():
            if(item.get("category") == "WSD"):
                result = item
                break

        return f"Date:{result['baseDate']}, Time:{result['baseTime']}, Wind Speed (m/s):{result['obsrValue']}"

    except Exception as e:
        print(e)
        return "fail"


if __name__ == "__main__":
    app.run(host="0.0.0.0")
