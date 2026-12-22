import base64,sys,cv2,numpy as np
from rapidocr_onnxruntime import RapidOCR
# The disposable VM has no signed-in accounts. Never output actual OCR text, identifiers or login codes.
pic = cv2.imdecode(np.frombuffer(base64.b64decode(sys.stdin.buffer.read()), np.uint8), cv2.IMREAD_COLOR)
assert pic is not None
lines, _ = RapidOCR()(cv2.resize(pic, None, fx=2.0,fy=2.0))
s = ''.join(x[1] for x in lines or []).replace(' ','')
terms=['登录','登陆','游客','体验','跳过','注册','二维码','微信','QQ','扫一扫','扫码','打开手机','同意','协议','网络','连接','失败','更新','本地','已点伴奏','点歌','搜索','开唱','录音','稍后','重试','进入','手机号','地区','地区限制','出错']
print('AUDIT WeSing window only, recognized known labels:', ','.join(t for t in terms if t in s), 'rows',len(lines or []))
