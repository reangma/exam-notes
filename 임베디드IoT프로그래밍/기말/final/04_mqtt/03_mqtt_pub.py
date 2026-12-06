#-*-coding:utf-8-*-
# 기능: 토픽에 메시지 한 번 publish 하고 끝 (= mosquitto_pub -t inTopic -m 1)
# 핀:   -
# URL:  -
# 키워드: MQTT publish 게시 한 번 보내기 inTopic paho connect disconnect
# 실행: ~/final/py 03_mqtt_pub.py inTopic 1     (인자 없으면 inTopic 에 "1")
# 메모: 확인은 다른 터미널에서 mosquitto_sub -d -t inTopic

import sys
import time
import paho.mqtt.client as mqtt

topic = sys.argv[1] if len(sys.argv) > 1 else "inTopic"
msg = sys.argv[2] if len(sys.argv) > 2 else "1"

mqttc = mqtt.Client()                    # 경고 없애려면 mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)
mqttc.connect("localhost", 1883, 60)     # broker = 이 RPi (다른 기기면 IP)
mqttc.loop_start()
mqttc.publish(topic, msg)                # 게시
print("publish", topic, msg)
time.sleep(0.5)                          # 실제로 나갈 시간
mqttc.loop_stop()
mqttc.disconnect()
