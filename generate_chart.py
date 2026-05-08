#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成大盘监控图表
"""

import json
import os
from datetime import datetime
import warnings
warnings.filterwarnings('ignore')

# 尝试导入matplotlib
try:
    import matplotlib
    matplotlib.use('Agg')  # 非交互式后端
    import matplotlib.pyplot as plt
    import matplotlib.dates as mdates
    HAS_MATPLOTLIB = True
except ImportError:
    HAS_MATPLOTLIB = False
    print("⚠️ matplotlib未安装，跳过图表生成")

def load_data():
    """加载监控数据"""
    try:
        with open('market_data.json', 'r', encoding='utf-8') as f:
            return json.load(f)
    except Exception as e:
        print(f"❌ 加载数据失败: {e}")
        return None

def generate_chart(data):
    """生成监控图表"""
    if not HAS_MATPLOTLIB:
        return None
    
    if not data or not data.get('history'):
        print("⚠️ 无历史数据，跳过图表生成")
        return None
    
    # 设置中文字体
    plt.rcParams['font.sans-serif'] = ['DejaVu Sans', 'Arial Unicode MS', 'SimHei']
    plt.rcParams['axes.unicode_minus'] = False
    
    history = data.get('history', {})
    
    # 创建图表
    fig, axes = plt.subplots(2, 2, figsize=(16, 12))
    fig.suptitle(f'A股大盘指数监控 - {datetime.now().strftime("%Y-%m-%d")}', 
                 fontsize=16, fontweight='bold')
    
    # 1. 三大指数走势对比
    ax1 = axes[0, 0]
    for name, records in history.items():
        if records:
            dates = [r['date'] for r in records]
            closes = [r['close'] for r in records]
            ax1.plot(range(len(dates)), closes, label=name, linewidth=2)
    
    ax1.set_title('三大指数走势对比（近30日）', fontsize=12)
    ax1.set_xlabel('交易日')
    ax1.set_ylabel('收盘价')
    ax1.legend()
    ax1.grid(True, alpha=0.3)
    
    # 2. 上证指数K线图
    ax2 = axes[0, 1]
    if '上证指数' in history and history['上证指数']:
        records = history['上证指数']
        dates = range(len(records))
        highs = [r['high'] for r in records]
        lows = [r['low'] for r in records]
        opens = [r['open'] for r in records]
        closes = [r['close'] for r in records]
        
        # 简化K线
        ax2.fill_between(dates, lows, highs, alpha=0.3, color='blue')
        ax2.plot(dates, closes, color='blue', linewidth=2)
        
        # 标注涨跌
        for i, r in enumerate(records):
            if r['close'] >= r['open']:
                ax2.scatter(i, r['close'], color='red', s=20)
            else:
                ax2.scatter(i, r['close'], color='green', s=20)
    
    ax2.set_title('上证指数走势（近30日）', fontsize=12)
    ax2.set_xlabel('交易日')
    ax2.set_ylabel('点位')
    ax2.grid(True, alpha=0.3)
    
    # 3. 成交量对比
    ax3 = axes[1, 0]
    for name, records in history.items():
        if records:
            dates = range(len(records))
            volumes = [r['volume']/100000000 for r in records]  # 转换为亿
            ax3.bar([d + 0.1 * list(history.keys()).index(name) for d in dates], 
                   volumes, alpha=0.5, label=name, width=0.3)
    
    ax3.set_title('成交量对比（近30日）', fontsize=12)
    ax3.set_xlabel('交易日')
    ax3.set_ylabel('成交量（亿）')
    ax3.legend()
    ax3.grid(True, alpha=0.3)
    
    # 4. 今日涨跌幅
    ax4 = axes[1, 1]
    realtime = data.get('realtime', [])
    if realtime:
        names = [r['name'] for r in realtime]
        changes = []
        for r in realtime:
            if r['close'] > 0:
                change = (r['current'] - r['close']) / r['close'] * 100
                changes.append(change)
            else:
                changes.append(0)
        
        colors = ['#FF4444' if c >= 0 else '#44AA44' for c in changes]
        bars = ax4.bar(names, changes, color=colors, alpha=0.8)
        ax4.axhline(y=0, color='black', linestyle='-', linewidth=0.5)
        ax4.set_title('今日涨跌幅（%）', fontsize=12)
        ax4.set_ylabel('涨跌幅（%）')
        
        for bar, change in zip(bars, changes):
            ax4.text(bar.get_x() + bar.get_width()/2., bar.get_height(),
                    f'{change:+.2f}%', ha='center', 
                    va='bottom' if change >= 0 else 'top', fontsize=10)
    
    plt.tight_layout()
    
    # 保存图表
    output_file = 'market_chart.png'
    plt.savefig(output_file, dpi=150, bbox_inches='tight', facecolor='white')
    plt.close()
    
    print(f"✅ 图表已保存: {output_file}")
    return output_file

def main():
    print("=" * 60)
    print("📈 生成监控图表")
    print("=" * 60)
    
    data = load_data()
    if not data:
        print("❌ 无数据")
        return
    
    chart_file = generate_chart(data)
    
    if chart_file:
        print(f"\n✅ 图表生成完成: {chart_file}")
    else:
        print("\n⚠️ 图表生成失败")

if __name__ == '__main__':
    main()
