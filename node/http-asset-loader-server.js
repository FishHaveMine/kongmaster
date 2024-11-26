const express = require('express');
const path = require('path');
const cors = require('cors');

const app = express();
app.use(cors());
const PORT = 3000;

// 静态文件服务：提供 translations 文件夹中的内容
app.use('/translations', express.static(path.join(__dirname, 'translations')));

// 健康检查或其他 API 路径
app.get('/', (req, res) => {
  res.send('HTTP Asset Loader Server is running.');
});

// 启动服务器
app.listen(PORT, () => {
  console.log(`Server is running at http://localhost:${PORT}`);
  console.log(`Translations available at http://localhost:${PORT}/translations`);
});
