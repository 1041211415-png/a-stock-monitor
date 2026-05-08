#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成大盘监控报告
"""

import json
import os
from datetime import datetime

def load_data():
    """加载监控数据"""
    try:
        with open('market_data.json', 'r', encoding='utf-8') as f:
            return json.load(f)
    except Exception as e:
        print(f"❌ 加载数据失败: {e}")
        return None

def format_change(current, prev):
    """格式化涨跌幅"""
    if prev > 0:
        change = (current - prev) / prev * 100
        symbol = '▲' if change >= 0 else '▼'
        return f"{symbol} {abs(change):.2f}%"
    return '--'

def format_amount(amount):
    """格式化成交额"""
    if amount >= 100000000:
        return f"{amount/100000000:.2f}亿"
    elif amount >= 10000:
        return f"{amount/10000:.2f}万"
    return f"{amount:.2f}"

def generate_report(data):
    """生成报告"""
    if not data:
        return None
    
    timestamp = data.get('timestamp', datetime.now().isoformat())
    realtime = data.get('realtime', [])
    history = data.get('history', {})
    
    # 构建报告
    report = f"""# 📊 A股大盘监控报告

**生成时间**: {timestamp}  
**监控类型**: {'实时' if realtime else '历史数据'}

---

## 实时行情

"""
    
    if realtime:
        for item in realtime:
            change = item['current'] - item['close']
            change_pct = (change / item['close'] * 100) if item['close'] > 0 else 0
            emoji = '🔴' if change >= 0 else '🟢'
            
            report += f"""### {item['name']} ({item['code']}) {emoji}

| 指标 | 数值 |
|------|------|
| 当前价格 | **{item['current']:.2f}** |
| 涨跌额 | {change:+.2f} |
| 涨跌幅 | {change_pct:+.2f}% |
| 今日最高 | {item['high']:.2f} |
| 今日最低 | {item['low']:.2f} |
| 成交量 | {format_amount(item['volume']*100)} |
| 成交额 | {format_amount(item['amount'])} |

"""
    else:
        report += "> 暂无实时数据\n\n"
    
    # 添加历史数据摘要
    if history:
        report += """## 历史数据摘要

"""
        for name, records in history.items():
            if records:
                latest = records[-1]
                prev = records[-2] if len(records) > 1 else latest
                change_pct = ((latest['close'] - prev['close']) / prev['close'] * 100 
                             if prev['close'] > 0 else 0)
                
                report += f"""### {name}

- 最近交易日: {latest['date']}
- 收盘价: {latest['close']:.2f} ({change_pct:+.2f}%)
- 最高: {latest['high']:.2f} / 最低: {latest['low']:.2f}
- 数据条数: {len(records)}条

"""
    
    report += f"""---

*本报告由GitHub Actions自动生成*  
*执行时间: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}*
"""
    
    return report

def main():
    print("=" * 60)
    print("📝 生成监控报告")
    print("=" * 60)
    
    data = load_data()
    if not data:
        print("❌ 无数据")
        return
    
    report = generate_report(data)
    if report:
        output_file = 'market_report.md'
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(report)
        print(f"✅ 报告已保存: {output_file}")
        
        # 同时输出到控制台
        print("\n" + "=" * 60)
        print("报告预览:")
        print("=" * 60)
        print(report[:1000] + "..." if len(report) > 1000 else report)
    else:
        print("❌ 报告生成失败")

if __name__ == '__main__':
    main()
