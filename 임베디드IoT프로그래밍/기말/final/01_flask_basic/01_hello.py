#-*-coding:utf-8-*-
# 기능: Flask 기본 Hello World + 고정 라우팅 + URL 변수(<name>)
# 핀:   -
# URL:  /  /led/on  /led/off  /user/<name>
# 키워드: flask 기본 hello 웹서버 시작 app.run 라우팅 route 이름 출력
# 실행: ~/final/py 01_hello.py   (종료 Ctrl+C)
# (정리 파일의 ex_hello 에서 자동 생성)

from flask import Flask

app = Flask(__name__)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led/on")
def led_on():
    return "LED ON"

@app.route("/led/off")
def led_off():
    return "LED OFF"

@app.route('/user/<name>')
def index(name):
    return "<h1>Hello World, {}!</h1>".format(name)

app.run(host="0.0.0.0")
