import openpyxl
import json

# 中文和英文的 JSON 数据
with open('zh-CN.json', 'r', encoding='utf-8') as file:
    data_chinese = json.load(file)

with open('en-US.json', 'r', encoding='utf-8') as file:
    data_english = json.load(file)



# 创建一个新的 Excel 文件
wb = openpyxl.Workbook()
ws = wb.active
ws.title = "Translations"

# 写入标题行
ws.append(["Code","Key", "Chinese Translation", "English Translation"])

# 将每个键及其对应的中文和英文翻译写入到 Excel 中
for key in data_chinese:
    ws.append(["kongmaster",key, data_chinese[key], data_english.get(key, "")])

# 保存文件
wb.save("translations.xlsx")

print("Excel 文件已生成：translations.xlsx")
