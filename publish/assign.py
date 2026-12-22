import json, os, re
from pathlib import Path

def update(event, path):
    issue = event["issue"]
    if (issue["user"]["id"] != 294417270 or issue["title"] != "[TOPSTAR] 更新公会插件分区" or
        event["repository"]["full_name"]!="oldfoxzhu-max/FOX-TOPSTAR"):
        raise ValueError("Not an authorized catalog request")
    payload = json.loads(issue["body"].strip())
    current = json.loads(path.read_text(encoding="utf-8"))
    if payload.get("revision") != current["revision"]:
        raise ValueError("分区版本已变化，请重新打开分区管理")
    changes = payload["map"]
    if type(changes) is not dict or not (1 <= len(changes) <= 64):
        raise ValueError("Invalid items")
    for key, groups in changes.items():
        if not re.fullmatch("[A-Za-z][A-Za-z0-9-]{0,29}",key) or key.lower() in {"desktop","constructor","prototype"}:
            raise ValueError("Invalid plugin identifier")
        if type(groups) is not list or len(groups)>7 or not all(type(x) is int and 0<=x<7 for x in groups):
            raise ValueError("Invalid group")
        current["map"][key] = sorted(set(groups))
    current["revision"] += 1
    path.write_text(json.dumps(current,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
if __name__=="__main__":
    update(json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text(encoding="utf-8")),Path("catalog/categories.json"))

