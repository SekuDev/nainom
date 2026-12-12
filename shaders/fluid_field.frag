#include <flutter/runtime_effect.glsl>
uniform vec2 uSize;
uniform float uPhase;
uniform vec3 uLight;
out vec4 fragColor;
void main() {
  vec2 uv=FlutterFragCoord().xy/max(uSize,vec2(1.0));
  float wave=sin(uv.x*7.0+uv.y*3.5+uPhase*2.7)*0.075;
  float d=abs(uv.y-0.76+wave-0.20*uv.x);
  float ribbon=exp(-d*d*170.0);
  float edgeDelta=d-0.048;
  float edge=exp(-edgeDelta*edgeDelta*900.0);
  vec2 p=uv-vec2(0.86-0.22*uPhase,0.2+0.13*uPhase);
  float bloom=exp(-dot(p,p)*8.0);
  float alpha=clamp(ribbon*0.13+edge*0.09+bloom*0.12,0.0,0.32);
  vec3 tint=mix(uLight*0.72,mix(uLight,vec3(1.0),0.38),clamp(edge+bloom,0.0,1.0));
  fragColor=vec4(tint*alpha,alpha);
}
