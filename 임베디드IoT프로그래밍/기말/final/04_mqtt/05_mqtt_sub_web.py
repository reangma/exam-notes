#-*-coding:utf-8-*-
# 기능: NodeMCU 가 sensor 토픽에 보내는 값을 구독해서 저장 → 웹 /value 로 최신 값 표시 + /led/<on|off> 로 inTopic publish
# 핀:   -   (NodeMCU 쪽: 07_arduino/05_mqtt_a0_publish, 02_mqtt_esp8266)
# URL:  /value  /led/on  /led/off
# 키워드: MQTT subscribe 구독 웹 flask 최신 값 센서 sensor 토픽 on_message global publish 조합 NodeMCU A0
# 실행: ~/final/py 05_mqtt_sub_web.py   (종료 Ctrl+C)
# 메모: NodeMCU 없이 확인 → mosquitto_pub -t sensor -m 512  →  curl localhost:5000/value

from flask import Flask
import paho.mqtt.client as mqtt

app = Flask(__name__)
latest = "no data"            # 마지막으로 받은 메시지


def on_connect(client, userdata, flags, rc):
    print("connected, rc =", rc)
    client.subscribe("sensor")          # 연결되면 구독 (재접속 때도 다시 구독됨)


def on_message(client, userdata, msg):
    global latest
    latest = msg.payload.decode()       # bytes → 문자열
    print(msg.topic, latest)


mqttc = mqtt.Client()
mqttc.on_connect = on_connect           # 괄호 없이 함수 이름만
mqttc.on_message = on_message


@app.route("/value")
def value():
    return "Sensor value: " + latest


@app.route("/led/<action>")
def led(action):
    if action == "on":
        mqttc.publish("inTopic", "1")
    elif action == "off":
        mqttc.publish("inTopic", "0")
    else:
        return "error"
    return "NodeMCU LED " + action


if __name__ == "__main__":
    mqttc.connect("localhost", 1883, 60)
    mqttc.loop_start()                  # 구독 처리는 백그라운드 (loop_forever 쓰면 Flask 가 안 돎)
    app.run(host="0.0.0.0")
