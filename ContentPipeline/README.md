# 内容包发布（在线更新）

客户端流程：

```text
GET manifest.json
  → 比较 version / minimumAppVersion
  → GET pack-vN.json
  → SHA-256 校验
  → 原子写入 App Group（downloaded_pack.json）
  → 刷新 Widget
```

失败时**保留旧包**；内置 `bundled_sentences.json` 始终作为回退。

## 文件格式

### manifest.json

```json
{
  "version": 2,
  "minimumAppVersion": "1.0.0",
  "url": "https://github.com/<you>/<repo>/releases/download/content-v2/pack-v2.json",
  "sha256": "<小写 hex>",
  "publishedAt": "2026-07-19T00:00:00Z",
  "sentenceCount": 53,
  "notes": "可选说明"
}
```

### pack-vN.json

与内置相同结构：

```json
{
  "schemaVersion": 1,
  "contentVersion": 2,
  "sentences": [ /* Sentence 对象数组 */ ]
}
```

## 本地算校验和

```bash
shasum -a 256 ContentPipeline/sample/pack-v2.json
# 或
python3 -c "import hashlib,pathlib; p=pathlib.Path('ContentPipeline/sample/pack-v2.json').read_bytes(); print(hashlib.sha256(p).hexdigest())"
```

把结果写入 `manifest.json` 的 `sha256`，并把 `url` 改成 pack 的**公网 HTTPS**地址。

## 推荐托管（起步）

1. 新建公开仓库 `oneline-content`（或挂在产品仓 `ContentPipeline/published`）
2. 创建 GitHub Release `content-v2`，上传 `pack-v2.json`
3. 再上传或 raw 发布 `manifest.json`（manifest 里的 url 指向 pack 的 release 资源）
4. 在 App **设置 → Manifest URL** 填：

```text
https://raw.githubusercontent.com/<you>/oneline-content/main/manifest.json
```

或 Releases 直链。

## App 内操作

- **检查更新**：按 manifest 安装更新  
- **强制重新下载**：同版本也重下并校验  
- **恢复内置内容**：删除已下载包  

## 样例

`ContentPipeline/sample/` 含：

- `pack-v2.json`：内置 50 + 3 条示例（共 53）
- `manifest.json`：已填好 sha256，**url 需改成你的公网地址**后才能被客户端拉到

当前 sample 的 sha256：

```text
193a6032a33f56f3ede0e1872d567a7ed069b1d38c9bc01a1e688424beb743f0
```

（若你改了 pack 文件，请重新计算。）
