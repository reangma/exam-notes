#-*-coding:utf-8-*-
# 기능: 기상청 초단기실황 API → 기온(T1H) 출력 (강의 today_forecast.py)
# 핀:   -
# URL:  -
# 키워드: 날씨 공공데이터 API requests json 기온 T1H 초단기실황 인증키 serviceKey
# 실행: ~/final/py 01_today_forecast.py   (종료 Ctrl+C)
# 메모: base_date 가 고정값 → 오늘 날짜로 바꿔야 결과 나옴 (02_base_time.py 참고)
# (정리 파일의 ex_forecast 에서 자동 생성)

import requests
import json
from urllib.parse import unquote
from pprint import pprint

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'

# 공공데이터포털에서 받은 일반 인증키(Encoding). 강의자료 p60 에 교수님 키 예시 있음
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'   # 일반 인증키(Encoding) — Pi 에선 _put_key.sh 가 채워 둠
decoded_key = unquote(encoded_key)                        # 일반 인증키(Decoding)

params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000', 'dataType': 'JSON',
          'base_date': '20261116', 'base_time': '0600', 'nx': '63', 'ny': '110'}

response = requests.get(url, params=params)               # GET 방식으로 요청

if 200 <= response.status_code < 300:                     # 강의: (>= 200) or (< 300)  → and 가 맞음
    r_dict = json.loads(response.text)                    # JSON 문자열 → 딕셔너리
    pprint(r_dict)

    r_resultcode = r_dict["response"]["header"]['resultCode']
    r_item = r_dict["response"]["body"]["items"]["item"]

    if r_resultcode == '00':
        for item in r_item:
            if (item.get("category") == "T1H"):           # 기온
                result = item
                break

        print(result)
        print("===================================================")
        print("Forecast date (YYMMDD): " + result['baseDate'])
        print("Forecast time (hhmm): " + result['baseTime'])
        print("Temperature (C): " + str(result['obsrValue']))
        print("===================================================")
