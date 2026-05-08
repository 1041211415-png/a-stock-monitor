#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
A股大盘指数监控系统
通过代理获取新浪/腾讯财经数据，生成K线图表
"""

import os
import sys
import json
import base64
import urllib.request
import urllib.error
import ssl
from datetime import datetime
from io import BytesIO
import warnings
warnings.filterwarnings('ignore')

# 忽略SSL证书验证
ssl._create_default_https_context = ssl._create_unverified_context

# ==================== 代理配置 ====================

def get_proxy_config():
    """从环境变量获取代理配置"""
    proxy_host = os.environ.get('PROXY_HOST', '')
    proxy_port = os.environ.get('PROXY_PORT', '443')
    proxy_user = os.environ.get('PROXY_USERNAME', '')
    proxy_pass = os.environ.get('PROXY_PASSWORD', '')
    
    if proxy_host and proxy_user and proxy_pass:
        proxy_url = f"http://{proxy_user}:{proxy_pass}@{proxy_host}:{proxy_port}"
        return {
            'http': proxy_url,
            'https': proxy_url
        }
    return None

def create_proxy_handler():
    """创建代理处理器"""
    proxy = get_proxy_config()
    if proxy:
        return urllib.request.ProxyHandler(proxy)
    return None

# ==================== 数据获取 ====================

def get_realtime_quotes(codes):
    """
    从新浪财经获取实时行情
    codes: 股票代码列表，如 ['sh000001', 'sz399001', 'sz399006']
    """
    url = f"http://hq.sinajs.cn/list={','.join(codes)}"
    
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        'Referer': 'http://finance.sina.com.cn'
    }
    
    try:
        req = urllib.request.Request(url, headers=headers)
        
        proxy_handler = create_proxy_handler()
        if proxy_handler:
            opener = urllib.request.build_opener(proxy_handler)
        else:
            opener = urllib.request.build_opener()
            
        with opener.open(req, timeout=15) as response:
            content = response.read().decode('gbk')
            return parse_sina_data(content)
    except Exception as e:
        print(f"❌ 获取实时数据失败: {e}")
        return None

def parse_sina_data(content):
    """解析新浪财经返回的数据"""
    results = []
    lines = content.strip().split('\n')
    
    for line in lines:
        if '=' in line:
            code_part = line.split('=')[0].split('_')[-1]
            data_part = line.split('"')[1] if '"' in line else ''
            
            if data_part:
                fields = data_part.split(',')
                if len(fields) > 10:
                    results.append({
                        'code': code_part.upper(),
                        'name': fields[0],
                        'open': float(fields[1]) if fields[1] else 0,
                        'close': float(fields[2]) if fields[2] else 0,
                        'current': float(fields[3]) if fields[3] else 0,
                        'high': float(fields[4]) if fields[4] else 0,
                        'low': float(fields[5]) if fields[5] else 0,
                        'volume': float(fields[8]) if fields[8] else 0,
                        'amount': float(fields[9]) if fields[9] else 0,
                        'datetime': fields[30] + ' ' + fields[31] if len(fields) > 31 else ''
                    })
    
    return results

def get_index_history(code, days=30):
    """
    从东方财富获取指数历史数据
    """
    # 指数代码转换
    code_clean = code.replace('sh', '').replace('sz', '')
    
    # 判断市场
    market = '1' if code.startswith('sh') else '0'
    
    url = f"http://push2his.eastmoney.com/api/qt/stock/kline/get"
    params = {
        'secid': f"{market}.{code_clean}",
        'fields1': 'f1,f2,f3,f4,f5,f6',
        'fields2': 'f51,f52,f53,f54,f55,f56,f57,f58,f59,f60,f61',
        'klt': '101',  # 日K线
        'fqt': '0',    # 不复权
        'end': '20500101',
        'lmt': days
    }
    
    query_string = '&'.join([f"{k}={v}" for k, v in params.items()])
    full_url = f"{url}?{query_string}"
    
    try:
        req = urllib.request.Request(full_url)
        req.add_header('User-Agent', 'Mozilla/5.0')
        req.add_header('Referer', 'http://quote.eastmoney.com/')
        
        proxy_handler = create_proxy_handler()
        if proxy_handler:
            opener = urllib.request.build_opener(proxy_handler)
        else:
            opener = urllib.request.build_opener()
            
        with opener.open(req, timeout=15) as response:
            data = json.loads(response.read().decode('utf-8'))
            
            if data.get('data') and data['data'].get('klines'):
                klines = data['data']['klines']
                records = []
                for kline in klines:
                    fields = kline.split(',')
                    records.append({
                        'date': fields[0],
                        'open': float(fields[1]),
                        'close': float(fields[2]),
                        'high': float(fields[3]),
                        'low': float(fields[4]),
                        'volume': float(fields[5]),
                        'amount': float(fields[6])
                    })
                return records
    except Exception as e:
        print(f"❌ 获取历史数据失败 ({code}): {e}")
    
    return None

def get_capital_flow():
    """
    获取北向资金流向
    """
    url = "http://push2.eastmoney.com/api/qt/kamtop/get"
    params = {
        'fltt': '2',
        'invt': '2',
        'cb': 'jQueryCallback',
        'ut': 'b2884a393a59ad64002216a306e2d18',
        'fields': 'f12,f13,f14,f62',
        'type': '2',
        '_': str(int(datetime.now().timestamp() * 1000))
    }
    
    query_string = '&'.join([f"{k}={v}" for k, v in params.items()])
    full_url = f"{url}?{query_string}"
    
    try:
        req = urllib.request.Request(full_url)
        req.add_header('User-Agent', 'Mozilla/5.0')
        req.add_header('Referer', 'http://data.eastmoney.com/')
        
        proxy_handler = create_proxy_handler()
        if proxy_handler:
            opener = urllib.request.build_opener(proxy_handler)
        else:
            opener = urllib.request.build_opener()
            
        with opener.open(req, timeout=15) as response:
            content = response.read().decode('utf-8')
            # 解析JSONP
            json_str = content[content.index('(') + 1 : content.rindex(')')]
            data = json.loads(json_str)
            return data
    except Exception as e:
        print(f"❌ 获取资金流向失败: {e}")
    
    return None

# ==================== 数据处理 ====================

def format_number(num):
    """格式化数字"""
    if num >= 100000000:
        return f"{num/100000000:.2f}亿"
    elif num >= 10000:
        return f"{num/10000:.2f}万"
    return f"{num:.2f}"

# ==================== 主程序 ====================

def main():
    print("=" * 60)
    print(f"📊 A股大盘监控系统")
    print(f"⏰ 执行时间: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 60)
    
    # 检查代理配置
    proxy = get_proxy_config()
    if proxy:
        print("✅ 代理已配置")
    else:
        print("⚠️ 未检测到代理配置，将尝试直连")
    
    # 获取实时数据
    print("\n📡 正在获取实时行情...")
    codes = ['sh000001', 'sz399001', 'sz399006']
    realtime_data = get_realtime_quotes(codes)
    
    if realtime_data:
        print("\n" + "=" * 60)
        print("【实时大盘指数】")
        print("=" * 60)
        
        for item in realtime_data:
            change = item['current'] - item['close']
            change_pct = (change / item['close'] * 100) if item['close'] > 0 else 0
            color = '🔴' if change >= 0 else '🟢'
            
            print(f"\n{item['name']} ({item['code']})")
            print(f"  当前价格: {item['current']:.2f}")
            print(f"  涨跌额:   {change:+.2f} ({change_pct:+.2f}%) {color}")
            print(f"  最高价:   {item['high']:.2f}")
            print(f"  最低价:   {item['low']:.2f}")
            print(f"  成交量:   {format_number(item['volume']*100)}")
            print(f"  成交额:   {format_number(item['amount'])}")
    else:
        print("❌ 无法获取实时数据")
    
    # 获取历史数据
    print("\n📈 正在获取历史K线数据...")
    
    indices = {
        '上证指数': 'sh000001',
        '深证成指': 'sz399001', 
        '创业板指': 'sz399006'
    }
    
    history_data = {}
    for name, code in indices.items():
        data = get_index_history(code, days=30)
        if data:
            history_data[name] = data
            print(f"  ✅ {name}: {len(data)}条数据")
        else:
            print(f"  ❌ {name}: 获取失败")
    
    # 输出摘要
    print("\n" + "=" * 60)
    print("【数据获取完成】")
    print("=" * 60)
    
    # 构建输出JSON（供后续步骤使用）
    output = {
        'timestamp': datetime.now().isoformat(),
        'realtime': realtime_data,
        'history': history_data,
        'status': 'success' if realtime_data else 'failed'
    }
    
    # 保存到文件（供其他步骤使用）
    with open('market_data.json', 'w', encoding='utf-8') as f:
        json.dump(output, f, ensure_ascii=False, indent=2)
    
    print("\n📁 数据已保存到 market_data.json")
    
    return output

if __name__ == '__main__':
    main()
