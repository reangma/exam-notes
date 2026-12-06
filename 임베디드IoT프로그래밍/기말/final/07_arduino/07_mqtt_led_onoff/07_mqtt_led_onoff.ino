// 기능: inTopic 으로 "on"/"off" 문자열 받아 외부 LED(D0) 제어 + 바뀐 상태를 outTopic 에 publish — mqtt_esp8266 변형
// 핀:   LED D0 ─ 220Ω ─ GND  (외부 LED 는 HIGH 가 켜짐, 내장 LED 와 반대!)
// 토픽: 구독 inTopic / 게시 outTopic   (RPi: mosquitto_pub -t inTopic -m on   /  mosquitto_sub -t outTopic)
// 키워드: 아두이노 NodeMCU MQTT 문자열 비교 on off payload String strcmp 외부 LED 상태 응답
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// 바꿀 곳: ssid, password, mqtt_server

#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";
const char* password = "ad123456789!";
const char* mqtt_server = "192.168.137.76";

int led_pin = D0;

WiFiClient espClient;
PubSubClient client(espClient);

void setup_wifi() {
  delay(10);
  Serial.print("Connecting to ");
  Serial.println(ssid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("");
  Serial.println("WiFi connected");
}

void callback(char* topic, byte* payload, unsigned int length) {
  String text = "";                         // payload(byte 배열) → String 으로 모으기
  for (int i = 0; i < length; i++) {
    text += (char)payload[i];
  }
  Serial.print("Message arrived [");
  Serial.print(topic);
  Serial.print("] ");
  Serial.println(text);

  if (text == "on" || text == "1") {        // String 은 == 로 비교 가능
    digitalWrite(led_pin, HIGH);
    client.publish("outTopic", "LED is ON");
  } else if (text == "off" || text == "0") {
    digitalWrite(led_pin, LOW);
    client.publish("outTopic", "LED is OFF");
  } else {
    client.publish("outTopic", "wrong message");
  }
}

void reconnect() {
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
      client.subscribe("inTopic");
    } else {
      Serial.print("failed, rc=");
      Serial.println(client.state());
      delay(5000);
    }
  }
}

void setup() {
  pinMode(led_pin, OUTPUT);
  Serial.begin(115200);
  setup_wifi();
  client.setServer(mqtt_server, 1883);
  client.setCallback(callback);
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();
}
