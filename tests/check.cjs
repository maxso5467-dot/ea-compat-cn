const fs = require('node:fs')
const assert = require('node:assert/strict')
const html = fs.readFileSync(require.resolve('../index.html'),'utf8')
const code = html.match(/<script id="engine">([\s\S]+?)<\/script>/)[1]
const inspect = require('node:vm').runInNewContext(code+'\ninspect')
function check(header, name, type, copy=false, size=8192) {
  const bytes = Buffer.from(header,'latin1')
  const [actual,,download] = inspect(bytes,name,size)
  assert.equal(actual,type)
  assert.equal(Boolean(download),copy)
}
const jet='\0\x01\0\0Standard Jet DB\0'
const j4=jet+'\x01\0\0\0'
check(j4,'样本.EAPX','Jet 4.0 文件头',true)
check(j4,'样本.eap','Jet 4.0 文件头')
check(j4,'样本.mdb','Jet 4.0 文件头')
check(jet+'\0\0\0\0','样本.eap','Jet 3.x 文件头')
check('SQLite format 3\0','错误命名.eapx','SQLite 数据库')
check('PK\x03\x04','压缩包.eapx','压缩包')
check('Rar!','示例.rar','压缩包')
check(jet,'截断.eapx','未识别的文件头')
check('','空文件','空文件',false,0)
check(j4,'过小.eapx','文件过短',false,24)
check(jet+'\x05\0\0\0','未知.eapx','未识别的文件头')
console.log('11 项文件头测试通过')
