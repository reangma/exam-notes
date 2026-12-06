#-*-coding:utf-8-*-
# 기능: 웹에서 /LED/on → inTopic 에 '1' publish → NodeMCU LED ON (강의 py_mqtt_client.py)
# 핀:   - (NodeMCU 쪽은 07_arduino/02_mqtt_esp8266)
# URL:  /  /LED/on  /LED/off
# 키워드: MQTT paho publish inTopic flask NodeMCU LED 웹 broker localhost 1883 loop_start
# 실행: ~/final/py 01_flask_mqtt.py   (종료 Ctrl+C)   템플릿: main.html
# 메모: 확인: 다른 터미널에서 mosquitto_sub -d -t inTopic
# (정리 파일의 ex_flask_mqtt 에서 자동 생성)

import paho.mqtt.client as mqtt
from flask import Flask, render_template, request

mqttc = mqtt.Client()                     # 2.x 에서 에러나면 mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)
app = Flask(__name__)
message = 'NodeMCU LED on'
led = {'name': 'NodeMCU LED pin', 'state': 'ON'}

@app.route('/')
def main():
    mqttc.publish('inTopic', '1')         # inTopic 에 "1" 게시 → NodeMCU LED ON
    templateData = {'message': message, 'led': led}
    return render_template('main.html', **templateData)

@app.route('/LED/<action>')
def action(action):
    if action == 'on':
        mqttc.publish('inTopic', '1')
        led['state'] = 'ON'
        message = 'NodeMCU LED on'
    if action == 'off':
        mqttc.publish('inTopic', '0')     # inTopic 에 "0" 게시 → NodeMCU LED OFF
        led['state'] = 'OFF'
        message = 'NodeMCU LED off'
    templateData = {'message': message, 'led': led}   # on/off 외 값이면 message 미정의 에러 (강의 코드 그대로)
    return render_template('main.html', **templateData)

mqttc.connect('localhost', 1883, 60)      # broker 연결 (IP, 포트, keepalive)
mqttc.loop_start()                        # MQTT client 실행 (background)
app.run(host='0.0.0.0', debug=False)      # Flask 실행 (여기서 멈춰 있음 → 맨 마지막)
