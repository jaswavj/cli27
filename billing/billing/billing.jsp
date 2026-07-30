<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, javax.servlet.http.*" %>
<jsp:useBean id="prod" class="product.productBean" />
<jsp:useBean id="userBn" class="user.userBean" />
<jsp:useBean id="bill" class="billing.billingBean" />
<%
String contextPaths = request.getContextPath();
Integer uid = (Integer) session.getAttribute("userId");
Vector attenderList = prod.getActiveAttenders();
int userDiscPer = (uid != null) ? userBn.getUserDiscPer(uid) : 100;
String lastBillNo = "";
try {
    Vector recentBills = bill.getBillsForPrint();
    if (recentBills != null && !recentBills.isEmpty()) {
        Vector lastRow = (Vector) recentBills.elementAt(0);
        if (lastRow.size() > 1 && lastRow.get(1) != null) {
            lastBillNo = lastRow.get(1).toString().trim();
        }
    }
} catch (Exception ex) {
    lastBillNo = "";
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Billing</title>
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover">
    <jsp:include page="/assets/common/head.jsp" />
    <style>
        :root {
            --pos-gold: var(--bill-gold, #c9a227);
            --pos-gold-dark: var(--bill-gold-dark, #a07c1a);
            --pos-gold-glow: rgba(201, 162, 39, .18);
            --pos-gold-soft: rgba(201, 162, 39, .12);
            --pos-gold-badge: rgba(201, 162, 39, .2);
            --mobile-browser-gap: 96px;
            --pos-green: #16a34a;
            --pos-green-light: #dcfce7;
            --pos-navy: #1e293b;
            --pos-navy-light: #334155;
            --pos-bg: #f8fafc;
            --pos-card: #ffffff;
            --pos-border: #e2e8f0;
            --pos-text: #0f172a;
            --pos-muted: #64748b;
            --pos-radius: 10px;
            --pos-shadow: 0 2px 12px rgba(15, 23, 42, 0.08);
        }

        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        html, body {
            height: 100%;
            overflow: hidden;
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            font-size: 13px;
            color: var(--pos-text);
            background: var(--pos-bg);
        }

        .pos-app {
            display: flex;
            flex-direction: column;
            height: 100vh;
            height: 100dvh;
            overflow: hidden;
        }

        .pos-nav { flex-shrink: 0; }

        /* ── Toolbar ── */
        .pos-toolbar {
            flex-shrink: 0;
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 14px;
            background: var(--pos-navy);
            color: #fff;
            border-bottom: 3px solid var(--pos-gold);
        }

        .pos-toolbar .tb-btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            height: 34px;
            padding: 0 14px;
            border: 1.5px solid rgba(255,255,255,.25);
            border-radius: 8px;
            background: rgba(255,255,255,.08);
            color: #fff;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: background .15s, border-color .15s;
            white-space: nowrap;
        }

        .pos-toolbar .tb-btn:hover {
            background: rgba(255,255,255,.16);
            border-color: rgba(255,255,255,.4);
        }

        .pos-toolbar .tb-btn.accent {
            background: var(--pos-gold);
            border-color: var(--pos-gold);
        }

        .pos-toolbar .tb-btn.accent:hover {
            background: var(--pos-gold-dark);
            border-color: var(--pos-gold-dark);
        }

        .pos-toolbar .tb-spacer { flex: 1; }

        .bill-no-badge {
            padding: 6px 16px;
            background: var(--pos-gold-badge);
            border: 1.5px solid var(--pos-gold);
            border-radius: 8px;
            font-size: 13px;
            font-weight: 800;
            letter-spacing: .3px;
            white-space: nowrap;
            color: var(--pos-gold);
        }

        .bill-no-badge:empty {
            display: none;
        }

        /* ── Main layout ── */
        .pos-main {
            flex: 1;
            min-height: 0;
            display: flex;
            gap: 0;
            overflow: hidden;
        }

        .pos-menu-panel {
            flex: 1;
            min-width: 0;
            display: flex;
            flex-direction: column;
            padding: 12px 14px;
            overflow: hidden;
        }

        .category-bar {
            display: flex;
            gap: 8px;
            overflow-x: auto;
            padding-bottom: 10px;
            flex-shrink: 0;
            scrollbar-width: thin;
        }

        .category-bar::-webkit-scrollbar { height: 4px; }

        .cat-pill {
            flex-shrink: 0;
            height: 36px;
            padding: 0 18px;
            border: 2px solid var(--pos-border);
            border-radius: 999px;
            background: var(--pos-card);
            color: var(--pos-text);
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all .15s;
        }

        .cat-pill:hover {
            border-color: var(--pos-gold);
            color: var(--pos-gold);
        }

        .cat-pill.active {
            background: var(--pos-gold);
            border-color: var(--pos-gold);
            color: #fff;
        }

        .menu-search-wrap {
            position: relative;
            flex-shrink: 0;
            margin-bottom: 12px;
        }

        .menu-search-wrap i {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--pos-muted);
            pointer-events: none;
        }

        #menuSearch {
            width: 100%;
            height: 42px;
            padding: 0 14px 0 40px;
            border: 2px solid var(--pos-border);
            border-radius: var(--pos-radius);
            font-size: 14px;
            outline: none;
            transition: border-color .15s;
            background: var(--pos-card);
        }

        #menuSearch:focus {
            border-color: var(--pos-gold);
            box-shadow: 0 0 0 3px var(--pos-gold-glow);
        }

        #productGrid {
            flex: 1;
            min-height: 0;
            overflow-y: auto;
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(130px, 1fr));
            gap: 10px;
            align-content: start;
            padding-right: 4px;
        }

        .prod-card {
            position: relative;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            min-height: 120px;
            padding: 14px 10px;
            background: var(--pos-card);
            border: 2px solid var(--pos-border);
            border-radius: var(--pos-radius);
            cursor: pointer;
            transition: all .15s;
            text-align: center;
            box-shadow: var(--pos-shadow);
        }

        .prod-card:hover {
            border-color: var(--pos-gold);
            transform: translateY(-2px);
        }

        .prod-card.selected {
            border-color: var(--pos-green);
            background: var(--pos-green-light);
        }

        .prod-badge {
            position: absolute;
            top: 8px;
            right: 8px;
            min-width: 22px;
            height: 22px;
            padding: 0 6px;
            background: var(--pos-gold);
            color: #fff;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 800;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .prod-icon {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--pos-gold-soft);
            color: var(--pos-gold);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            margin-bottom: 8px;
        }

        .prod-name {
            font-size: 12px;
            font-weight: 700;
            line-height: 1.3;
            margin-bottom: 4px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .prod-price {
            font-size: 13px;
            font-weight: 800;
            color: var(--pos-gold);
        }

        .prod-stock {
            font-size: 10px;
            font-weight: 700;
            margin-top: 4px;
            padding: 2px 8px;
            border-radius: 999px;
            letter-spacing: .2px;
        }

        .prod-stock.ok { background: #dcfce7; color: #15803d; }
        .prod-stock.low { background: #fef3c7; color: #b45309; }
        .prod-stock.out { background: #fee2e2; color: #dc2626; }

        .pos-loading, .pos-empty {
            grid-column: 1 / -1;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 10px;
            padding: 40px;
            color: var(--pos-muted);
            font-size: 14px;
        }

        .pos-empty i { font-size: 36px; opacity: .4; }

        /* ── Cart sidebar ── */
        .pos-cart-panel {
            width: 340px;
            flex-shrink: 0;
            display: flex;
            flex-direction: column;
            background: var(--pos-card);
            border-left: 2px solid var(--pos-border);
            box-shadow: -4px 0 16px rgba(15, 23, 42, .06);
        }

        .cart-header {
            padding: 14px 16px;
            background: var(--pos-navy);
            color: #fff;
        }

        .cart-header-toggle {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            width: 100%;
        }

        .cart-header-main { min-width: 0; }

        .cart-chevron {
            display: none;
            font-size: 14px;
            opacity: .85;
            transition: transform .2s;
            flex-shrink: 0;
        }

        .cart-header h2 {
            font-size: 16px;
            font-weight: 800;
            margin-bottom: 2px;
        }

        #cartCount {
            font-size: 12px;
            opacity: .75;
        }

        #cartItems {
            flex: 1;
            min-height: 0;
            overflow-y: auto;
            padding: 10px;
        }

        .cart-body {
            flex: 1;
            min-height: 0;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }

        .cart-empty {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 40px 20px;
            color: var(--pos-muted);
            text-align: center;
        }

        .cart-empty i { font-size: 32px; opacity: .35; }

        .cart-item {
            display: grid;
            grid-template-columns: 1fr auto auto;
            grid-template-rows: auto auto;
            gap: 4px 8px;
            padding: 10px;
            margin-bottom: 8px;
            background: var(--pos-bg);
            border: 1px solid var(--pos-border);
            border-radius: 8px;
            align-items: center;
        }

        .cart-remove {
            grid-row: 1 / 3;
            grid-column: 3;
            width: 28px;
            height: 28px;
            border: none;
            border-radius: 6px;
            background: #fee2e2;
            color: #dc2626;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            align-self: start;
        }

        .cart-item-info { grid-column: 1; }

        .cart-item-name {
            font-size: 13px;
            font-weight: 700;
            line-height: 1.3;
        }

        .cart-item-unit {
            font-size: 11px;
            color: var(--pos-muted);
        }

        .cart-qty-wrap {
            grid-column: 2;
            grid-row: 1 / 3;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .qty-btn {
            width: 28px;
            height: 28px;
            border: 1.5px solid var(--pos-border);
            border-radius: 6px;
            background: var(--pos-card);
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            line-height: 1;
        }

        .qty-btn:hover { border-color: var(--pos-gold); color: var(--pos-gold); }

        .qty-inp {
            width: 44px;
            height: 28px;
            border: 1.5px solid var(--pos-border);
            border-radius: 6px;
            text-align: center;
            font-size: 13px;
            font-weight: 700;
            -moz-appearance: textfield;
        }

        .qty-inp::-webkit-outer-spin-button,
        .qty-inp::-webkit-inner-spin-button { -webkit-appearance: none; margin: 0; }

        .cart-line-total {
            grid-column: 1;
            font-size: 13px;
            font-weight: 800;
            color: var(--pos-gold);
        }

        .cart-footer {
            flex-shrink: 0;
            padding: 14px 16px;
            border-top: 2px solid var(--pos-border);
            background: var(--pos-bg);
        }

        .cart-total-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }

        .cart-total-label {
            font-size: 14px;
            font-weight: 700;
            color: var(--pos-muted);
        }

        #cartTotal {
            font-size: 22px;
            font-weight: 900;
            color: var(--pos-navy);
        }

        #continueBillBtn {
            width: 100%;
            height: 46px;
            border: none;
            border-radius: var(--pos-radius);
            background: var(--pos-gold);
            color: #fff;
            font-size: 15px;
            font-weight: 800;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: background .15s;
        }

        #continueBillBtn:hover:not(:disabled) { background: var(--pos-gold-dark); }
        #continueBillBtn:disabled { opacity: .6; cursor: not-allowed; }

        /* ── Checkout modal ── */
        #billCheckoutModal .modal-header {
            background: var(--pos-navy);
            color: #fff;
        }

        #billCheckoutModal .modal-title { font-weight: 800; }

        .checkout-section {
            margin-bottom: 16px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--pos-border);
        }

        .checkout-section:last-child { border-bottom: none; margin-bottom: 0; padding-bottom: 0; }

        .checkout-section-title {
            font-size: 12px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: .5px;
            color: var(--pos-navy);
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .checkout-section-title i { color: var(--pos-gold); }

        .ck-toggle {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            height: 32px;
            padding: 0 12px;
            border: 1.5px solid var(--pos-border);
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            background: var(--pos-card);
        }

        #modalBillItems {
            max-height: 220px;
            overflow-y: auto;
        }

        .modal-bill-item {
            display: grid;
            grid-template-columns: 1fr auto auto auto;
            gap: 8px;
            align-items: center;
            padding: 8px 10px;
            margin-bottom: 6px;
            background: var(--pos-bg);
            border-radius: 8px;
            border: 1px solid var(--pos-border);
        }

        .modal-item-name { font-size: 13px; font-weight: 700; }
        .modal-item-unit { font-size: 11px; color: var(--pos-muted); }
        .modal-item-total { font-size: 13px; font-weight: 800; color: var(--pos-gold); white-space: nowrap; }
        .modal-empty-items { padding: 20px; text-align: center; color: var(--pos-muted); }

        .checkout-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 10px;
        }

        .checkout-grid.cols-3 { grid-template-columns: repeat(3, 1fr); }

        .ck-field { display: flex; flex-direction: column; gap: 4px; }

        .ck-label {
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: .4px;
            color: var(--pos-muted);
        }

        .ck-inp, .ck-sel {
            height: 36px;
            border: 1.5px solid var(--pos-border);
            border-radius: 7px;
            padding: 0 10px;
            font-size: 13px;
            outline: none;
            width: 100%;
        }

        .ck-inp:focus, .ck-sel:focus {
            border-color: var(--pos-gold);
            box-shadow: 0 0 0 3px var(--pos-gold-glow);
        }

        .ck-inp.readonly { background: #f1f5f9; font-weight: 700; }

        .ck-inp.payable-highlight {
            font-size: 18px;
            font-weight: 900;
            color: var(--pos-gold);
            text-align: center;
        }

        .checkout-actions {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            justify-content: flex-end;
        }

        .ck-btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            height: 40px;
            padding: 0 18px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            border: 1.5px solid transparent;
            transition: all .15s;
        }

        .ck-btn-save { background: var(--pos-navy); color: #fff; }
        .ck-btn-save:hover { background: var(--pos-navy-light); }
        .ck-btn-print { background: var(--pos-gold); color: #fff; }
        .ck-btn-print:hover { background: var(--pos-gold-dark); }
        .ck-btn-outline { background: #fff; border-color: var(--pos-border); color: var(--pos-text); }
        .ck-btn-outline:hover { border-color: var(--pos-gold); color: var(--pos-gold); }

        /* ── Hidden legacy layer ── */
        .legacy-hidden {
            position: absolute;
            width: 1px;
            height: 1px;
            padding: 0;
            margin: -1px;
            overflow: hidden;
            clip: rect(0, 0, 0, 0);
            white-space: nowrap;
            border: 0;
        }

        .legacy-hidden .btbl {
            width: 100%;
            border-collapse: collapse;
        }

        /* Bootstrap btn compat for billing.js rows */
        .btn { display: inline-flex; align-items: center; gap: 3px; cursor: pointer; border: 1px solid transparent; border-radius: 4px; padding: 2px 8px; font-size: 11.5px; font-weight: 600; }
        .btn-sm { padding: 2px 7px; font-size: 11px; }
        .btn-danger { background: #dc3545; color: #fff; }

        .disc-cell { display: flex; gap: 3px; align-items: center; }
        .disc-type-sel { width: 38px; min-width: 38px; height: 26px; border: 1px solid #ddd; border-radius: 3px; font-size: 11px; font-weight: 700; }
        .disc-cell .disc-inp { flex: 1; min-width: 0; height: 26px; border: 1px solid #ddd; border-radius: 3px; padding: 0 4px; font-size: 12px; text-align: right; }

        #exchangePointBanner {
            position: fixed;
            top: 60px;
            left: 50%;
            transform: translateX(-50%);
            z-index: 1050;
            max-width: 90%;
        }

        /* ── Mobile ── */
        @media (max-width: 900px) {
            .pos-main {
                flex-direction: column;
                overflow: visible;
            }
            .pos-menu-panel {
                flex: 1;
                min-height: 0;
                overflow: hidden;
                /* Reserve space for fixed cart bar + iPhone browser URL bar */
                padding-bottom: calc(158px + env(safe-area-inset-bottom, 0px) + var(--mobile-browser-gap));
            }
            .pos-cart-panel {
                position: fixed;
                left: 0;
                right: 0;
                bottom: 0;
                z-index: 400;
                width: 100%;
                flex-shrink: 0;
                border-left: none;
                border-top: 2px solid var(--pos-border);
                box-shadow: 0 -6px 24px rgba(15, 23, 42, .16);
                max-height: none;
                padding-bottom: calc(env(safe-area-inset-bottom, 0px) + var(--mobile-browser-gap));
            }
            .pos-cart-panel .cart-header {
                cursor: pointer;
                user-select: none;
            }
            .pos-cart-panel .cart-chevron { display: block; }
            .pos-cart-panel.cart-collapsed .cart-chevron { transform: rotate(180deg); }
            .pos-cart-panel.cart-collapsed .cart-body { display: none; }
            .pos-cart-panel:not(.cart-collapsed) {
                max-height: min(70vh, calc(100dvh - 120px));
            }
            .pos-cart-panel:not(.cart-collapsed) .cart-body {
                flex: 1;
                min-height: 0;
                overflow: hidden;
            }
            .pos-cart-panel:not(.cart-collapsed) #cartItems {
                max-height: min(38vh, 280px);
                overflow-y: auto;
            }
            .cart-footer {
                flex-shrink: 0;
                padding: 10px 14px 12px;
            }
            .cart-total-row { margin-bottom: 8px; }
            #continueBillBtn {
                width: 100%;
                min-height: 44px;
                flex-shrink: 0;
            }

            /* Bill checkout modal — clear iPhone browser URL bar */
            #billCheckoutModal .modal-content {
                min-height: 100dvh;
                display: flex;
                flex-direction: column;
            }
            #billCheckoutModal .modal-body {
                flex: 1;
                min-height: 0;
                overflow-y: auto;
            }
            #billCheckoutModal .modal-footer.checkout-actions {
                flex-shrink: 0;
                padding: 12px 14px calc(12px + env(safe-area-inset-bottom, 0px) + var(--mobile-browser-gap));
            }
            #billCheckoutModal .checkout-actions {
                justify-content: stretch;
            }
            #billCheckoutModal .ck-btn {
                flex: 1 1 auto;
                justify-content: center;
                min-height: 44px;
            }

            #productGrid { grid-template-columns: repeat(auto-fill, minmax(110px, 1fr)); }
            .checkout-grid, .checkout-grid.cols-3 { grid-template-columns: repeat(2, 1fr); }
        }

        @media (max-width: 480px) {
            .pos-toolbar { flex-wrap: wrap; padding: 6px 10px; }
            .pos-toolbar .tb-btn { height: 32px; padding: 0 10px; font-size: 11px; }
            .checkout-grid, .checkout-grid.cols-3 { grid-template-columns: 1fr; }
            .pos-menu-panel {
                padding-bottom: calc(148px + env(safe-area-inset-bottom, 0px) + var(--mobile-browser-gap));
            }
            .cart-footer {
                display: grid;
                grid-template-columns: 1fr auto;
                gap: 8px 10px;
                align-items: center;
                padding: 10px 14px 12px;
            }
            .cart-total-row {
                margin-bottom: 0;
                flex-direction: column;
                align-items: flex-start;
                gap: 2px;
            }
            #cartTotal { font-size: 20px; }
            #continueBillBtn {
                grid-column: 2;
                grid-row: 1 / span 2;
                width: auto;
                min-width: 132px;
                min-height: 52px;
                padding: 0 12px;
                font-size: 13px;
            }
        }
    </style>
</head>
<body>
<div class="pos-app">

    <div class="pos-nav">
        <jsp:include page="/assets/navbar/navbar.jsp" />
    </div>

    <!-- Toolbar -->
    <div class="pos-toolbar">
        <button type="button" class="tb-btn" data-bs-toggle="modal" data-bs-target="#quotationListModal">
            <i class="fa-solid fa-clock"></i> Hold List
        </button>
        <button type="button" class="tb-btn" data-bs-toggle="modal" data-bs-target="#duplicateBillModal">
            <i class="fa-solid fa-copy"></i> Duplicate
        </button>
        <button type="button" class="tb-btn accent" onclick="focusBarcodeScan()" title="Barcode scanner">
            <i class="fa-solid fa-barcode"></i> Scan
        </button>
        <button type="button" class="tb-btn" onclick="focusMenuSearch()" title="Search menu">
            <i class="fa-solid fa-magnifying-glass"></i> Search
        </button>
        <div class="tb-spacer"></div>
        <div class="bill-no-badge" id="billNoSpan"<% if (!lastBillNo.isEmpty()) { %> data-bill-no="<%= lastBillNo %>"<% } %>><% if (!lastBillNo.isEmpty()) { %>Last Bill: <%= lastBillNo %><% } %></div>
    </div>

    <!-- POS Main -->
    <div class="pos-main">
        <!-- Left: Menu -->
        <div class="pos-menu-panel">
            <div class="category-bar" id="categoryBar">
                <div class="pos-loading"><i class="fa-solid fa-spinner fa-spin"></i> Loading categories…</div>
            </div>
            <div class="menu-search-wrap">
                <i class="fa-solid fa-magnifying-glass"></i>
                <input type="text" id="menuSearch" placeholder="Search menu items…" autocomplete="off">
            </div>
            <div id="productGrid">
                <div class="pos-loading"><i class="fa-solid fa-spinner fa-spin"></i> Loading products…</div>
            </div>
        </div>

        <!-- Right: Cart -->
        <aside class="pos-cart-panel cart-collapsed" id="posCartPanel">
            <div class="cart-header" id="cartHeaderToggle" role="button" aria-expanded="false" aria-controls="cartBody">
                <div class="cart-header-toggle">
                    <div class="cart-header-main">
                        <h2><i class="fa-solid fa-basket-shopping"></i> Your Order</h2>
                        <div id="cartCount">0 items</div>
                    </div>
                    <i class="fa-solid fa-chevron-up cart-chevron" aria-hidden="true"></i>
                </div>
            </div>
            <div class="cart-body" id="cartBody">
                <div id="cartItems">
                    <div class="cart-empty">
                        <i class="fa-solid fa-basket-shopping"></i>
                        <p>No items selected</p>
                    </div>
                </div>
            </div>
            <div class="cart-footer">
                <div class="cart-total-row">
                    <span class="cart-total-label">Subtotal</span>
                    <span id="cartTotal">₹0.00</span>
                </div>
                <button type="button" id="continueBillBtn" onclick="continueToBill()">
                    <i class="fa-solid fa-circle-check"></i> Continue to Bill
                </button>
            </div>
        </aside>
    </div>
</div>

<!-- Exchange Point Banner -->
<div id="exchangePointBanner" class="alert alert-success alert-dismissible d-none" role="alert">
    <i class="fas fa-coins me-1"></i>
    <strong>Exchange Points: ₹<span id="exchangePointValue">0</span></strong>&nbsp;
    <button type="button" class="btn btn-sm btn-success py-0 px-2" onclick="applyExchangePointDiscount()" style="font-size:11px;">
        <i class="fas fa-tag me-1"></i>Use as Discount
    </button>
    <button type="button" class="btn-close" onclick="dismissExchangePointBanner()" aria-label="Close"></button>
</div>

<!-- ═══ Hidden legacy fields for billing.js ═══ -->
<div class="legacy-hidden" aria-hidden="true">
    <input type="hidden" id="customerId" value="0">
    <input type="hidden" id="customerCreditLimit" value="0">
    <input type="hidden" id="customerExchangePoint" value="0">
    <input type="hidden" id="exchangePointUsed" value="0">
    <input type="checkbox" id="isTaxBill" checked hidden>
    <input type="checkbox" id="isCommission" hidden>

    <input type="text" id="productSearch" autocomplete="off">
    <input type="text" id="productCode">
    <input type="text" id="productName" name="productName">
    <input type="number" id="productQty" value="1" min="1">
    <input type="number" id="productPrice" min="0">
    <select id="productUnit" disabled><option value="">Unit</option><option value="gram">Gram</option></select>
    <input type="hidden" id="productUnitId" value="">
    <input type="hidden" id="productUnitName" value="">
    <input type="hidden" id="productConvertionUnit" value="">
    <input type="hidden" id="productDiscount" value="0">
    <span id="qtyLabel"> Qty </span>
    <span id="stockBadge" style="display:none;"></span>

    <input type="text" id="priceTotal" value="0" class="only-numbers">
    <input type="text" id="discountTotal" value="0" class="only-numbers">
    <input type="text" id="commissionTotal" value="0" class="only-numbers">
    <input type="text" id="grandTotal" value="0" class="only-numbers">
    <input type="text" id="finalDiscount" value="0" class="only-numbers">
    <input type="text" id="payableAmount" value="0" class="only-numbers">

    <select id="mode">
        <option value="1">Cash</option>
        <option value="2">Bank</option>
        <option value="3">Mixed</option>
    </select>
    <select id="type">
        <option value="1">UPI</option>
        <option value="2">Debit Card</option>
        <option value="3">Credit Card</option>
        <option value="4">Net Banking</option>
        <option value="5">Wallet</option>
    </select>
    <input type="text" id="paid" value="0" class="only-numbers">
    <input type="text" id="bankPaid" value="0" class="only-numbers">
    <input type="text" id="balance" value="0" class="only-numbers">

    <select id="attenderId">
        <option value="0">— Attender —</option>
        <% if (attenderList != null) {
            for (int i = 0; i < attenderList.size(); i++) {
                Vector row = (Vector) attenderList.elementAt(i);
                int attId = (Integer) row.get(0);
                String attName = row.get(1).toString();
                String attCode = row.size() > 2 && row.get(2) != null ? row.get(2).toString() : "";
        %>
        <option value="<%= attId %>"><%= attName %><%= attCode.isEmpty() ? "" : " (" + attCode + ")" %></option>
        <%  }
           } %>
    </select>

    <button type="button" id="saveBillBtn" onclick="saveBill()">Save</button>
    <div id="quotationBtnDiv"><button type="button" onclick="saveQuotation()">Hold</button></div>
    <div id="quotationPrintBtnDiv" style="display:none;"><button type="button" onclick="printSavedQuotation()">Print Hold</button></div>

    <!-- Hidden billBody table -->
    <table class="btbl">
        <thead>
            <tr>
                <th>#</th><th>Code</th><th>Item Name</th><th>Qty</th><th>Price</th>
                <th>Discount</th><th>Commission</th><th>Total</th><th>Action</th>
            </tr>
        </thead>
        <tbody id="billBody"></tbody>
    </table>
</div>

<!-- ═══ Bill Checkout Modal ═══ -->
<div class="modal fade" id="billCheckoutModal" tabindex="-1" aria-labelledby="billCheckoutModalLabel" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-lg modal-dialog-scrollable modal-fullscreen-md-down">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="billCheckoutModalLabel">
                    <i class="fa-solid fa-receipt me-2"></i>Bill Checkout
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">

                <!-- Order Items -->
                <div class="checkout-section">
                    <div class="checkout-section-title"><i class="fa-solid fa-list"></i> Order Items</div>
                    <div id="modalBillItems">
                        <div class="modal-empty-items">No items in bill</div>
                    </div>
                </div>

                <!-- Customer -->
                <div class="checkout-section">
                    <div class="checkout-section-title"><i class="fa-solid fa-user"></i> Customer Details</div>
                    <div class="checkout-grid">
                        <div class="ck-field" style="position:relative;">
                            <label class="ck-label" for="customerName">Customer Name</label>
                            <input type="text" id="customerName" class="ck-inp" placeholder="Name (optional)" autocomplete="off">
                        </div>
                        <div class="ck-field" style="position:relative;">
                            <label class="ck-label" for="customerPhn">Phone No</label>
                            <input type="text" id="customerPhn" class="ck-inp" placeholder="Phone (optional)" autocomplete="off">
                        </div>
                        <% if (attenderList != null && attenderList.size() > 0) { %>
                        <div class="ck-field">
                            <label class="ck-label" for="modalAttenderId">Attender</label>
                            <select id="modalAttenderId" class="ck-sel">
                                <option value="0">— Select —</option>
                                <% for (int i = 0; i < attenderList.size(); i++) {
                                    Vector row = (Vector) attenderList.elementAt(i);
                                    int attId = (Integer) row.get(0);
                                    String attName = row.get(1).toString();
                                    String attCode = row.size() > 2 && row.get(2) != null ? row.get(2).toString() : "";
                                %>
                                <option value="<%= attId %>"><%= attName %><%= attCode.isEmpty() ? "" : " (" + attCode + ")" %></option>
                                <% } %>
                            </select>
                        </div>
                        <% } %>
                    </div>
                </div>

                <!-- Bill Summary -->
                <div class="checkout-section">
                    <div class="checkout-section-title"><i class="fa-solid fa-calculator"></i> Bill Summary</div>
                    <div class="checkout-grid cols-3">
                        <div class="ck-field">
                            <label class="ck-label" for="modalPriceTotal">Price Total</label>
                            <input type="text" id="modalPriceTotal" class="ck-inp readonly" readonly>
                        </div>
                        <div class="ck-field">
                            <label class="ck-label" for="modalFinalDiscount">Extra Disc</label>
                            <input type="text" id="modalFinalDiscount" class="ck-inp only-numbers" value="0">
                        </div>
                        <div class="ck-field">
                            <label class="ck-label" for="modalPayableAmount">Payable</label>
                            <input type="text" id="modalPayableAmount" class="ck-inp readonly payable-highlight" readonly>
                        </div>
                    </div>
                </div>

                <!-- Payment -->
                <div class="checkout-section">
                    <div class="checkout-section-title"><i class="fa-solid fa-credit-card"></i> Payment</div>
                    <div class="checkout-grid cols-3">
                        <div class="ck-field">
                            <label class="ck-label" for="modalMode">Pay Mode</label>
                            <select id="modalMode" class="ck-sel">
                                <option value="1">Cash</option>
                                <option value="2">Bank</option>
                                <option value="3">Mixed</option>
                            </select>
                        </div>
                        <div class="ck-field">
                            <label class="ck-label" for="modalType">Pay Type</label>
                            <select id="modalType" class="ck-sel">
                                <option value="1">UPI</option>
                                <option value="2">Debit Card</option>
                                <option value="3">Credit Card</option>
                                <option value="4">Net Banking</option>
                                <option value="5">Wallet</option>
                            </select>
                        </div>
                        <div class="ck-field">
                            <label class="ck-label" for="modalPaid">Cash Paid</label>
                            <input type="text" id="modalPaid" class="ck-inp only-numbers" value="0">
                        </div>
                        <div class="ck-field">
                            <label class="ck-label" for="modalBankPaid">Bank Paid</label>
                            <input type="text" id="modalBankPaid" class="ck-inp only-numbers" value="0">
                        </div>
                        <div class="ck-field">
                            <label class="ck-label" for="modalBalance">Balance</label>
                            <input type="text" id="modalBalance" class="ck-inp only-numbers" value="0">
                        </div>
                    </div>
                </div>

            </div>
            <div class="modal-footer checkout-actions">
                <button type="button" class="ck-btn ck-btn-save" id="modalSaveBillBtn" onclick="saveBill()">
                    <i class="fa-regular fa-floppy-disk"></i> Save Bill
                </button>
                <button type="button" class="ck-btn ck-btn-print" onclick="printBill()">
                    <i class="fa-solid fa-print"></i> Print
                </button>
                <div id="modalQuotationBtnDiv">
                    <button type="button" class="ck-btn ck-btn-outline" onclick="saveQuotation()">
                        <i class="fa-solid fa-clock"></i> Hold
                    </button>
                </div>
                <div id="modalQuotationPrintBtnDiv" style="display:none;">
                    <button type="button" class="ck-btn ck-btn-outline" onclick="printSavedQuotation()">
                        <i class="fa-solid fa-print"></i> Print Hold
                    </button>
                </div>
                <button type="button" class="ck-btn ck-btn-outline" onclick="newBill()">
                    <i class="fa-solid fa-rotate"></i> New
                </button>
            </div>
        </div>
    </div>
</div>

<!-- ═══ MODALS ═══ -->
<%@ include file="duplicateBillModal.jsp" %>
<%@ include file="quotationList.jsp" %>

<!-- Order List Modal -->
<div class="modal fade" id="orderListModal" tabindex="-1" aria-labelledby="orderListModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-fullscreen-sm-down">
        <div class="modal-content">
            <div class="modal-header bg-success text-white">
                <h5 class="modal-title" id="orderListModalLabel">
                    <i class="fas fa-utensils me-2"></i>Pending Orders
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-2 p-md-3">
                <div id="orderListSpinner" class="text-center" style="display:none;">
                    <div class="spinner-border text-success" role="status"><span class="visually-hidden">Loading</span></div>
                </div>
                <div id="orderListContent">
                    <div class="d-none d-md-block">
                        <div class="table-responsive">
                            <table class="table table-bordered table-hover table-sm">
                                <thead class="table-light">
                                    <tr><th>Order No</th><th>Table</th><th>Date</th><th>Time</th><th>Status</th><th>Actions</th></tr>
                                </thead>
                                <tbody id="orderListTableBody"></tbody>
                            </table>
                        </div>
                    </div>
                    <div class="d-md-none" id="orderListCardsBody"></div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Available Cheques Modal -->
<div class="modal fade" id="availableChequesModal" tabindex="-1" aria-labelledby="availableChequesModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header bg-primary text-white">
                <h5 class="modal-title" id="availableChequesModalLabel">
                    <i class="fas fa-money-check-alt me-2"></i>Available Cheques for <span id="chequeCustomerName"></span>
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div id="chequeLoadingSpinner" class="text-center" style="display:none;">
                    <div class="spinner-border text-primary" role="status"><span class="visually-hidden">Loading</span></div>
                </div>
                <div id="chequeContent">
                    <div class="table-responsive">
                        <table class="table table-bordered table-hover table-sm">
                            <thead class="table-light">
                                <tr><th>#</th><th>Cheque Number</th><th>Entry Date</th><th>Bank Name</th><th>Status</th></tr>
                            </thead>
                            <tbody id="chequeTableBody">
                                <tr><td colspan="5" class="text-center text-muted">No cheques available</td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<!-- Product History Modal -->
<div class="modal fade" id="productHistoryModal" tabindex="-1" aria-labelledby="productHistoryModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-fullscreen-sm-down">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="productHistoryModalLabel">
                    Last 6 Bills — <span id="historyProductName"></span>
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div id="historyLoadingSpinner" class="text-center" style="display:none;">
                    <div class="spinner-border text-primary" role="status"><span class="visually-hidden">Loading</span></div>
                </div>
                <div id="historyContent" class="table-responsive">
                    <table class="table table-bordered table-sm">
                        <thead>
                            <tr>
                                <th>Bill No</th><th>Date</th><th>Time</th><th>Customer</th>
                                <th>Qty</th><th>Price</th><th>Discount</th><th>Total</th>
                            </tr>
                        </thead>
                        <tbody id="historyTableBody">
                            <tr><td colspan="8" class="text-center">No history available</td></tr>
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<!-- ═══ SCRIPTS ═══ -->
<script>
    var contextPath = '<%=contextPaths%>';
    var userMaxDiscPer = <%=userDiscPer%>;
</script>
<script src="bluetoothPrinter.js"></script>
<script src="billing.js"></script>
<script src="billing-pos.js"></script>
<script>
(function () {
    'use strict';

    /* ── Toolbar helpers ── */
    window.focusBarcodeScan = function () {
        var el = document.getElementById('productSearch');
        if (el) { el.focus(); el.select(); }
    };

    window.focusMenuSearch = function () {
        var el = document.getElementById('menuSearch');
        if (el) { el.focus(); el.select(); }
    };

    /* ── Modal ↔ hidden field sync map ── */
    var syncPairs = [
        ['modalAttenderId', 'attenderId'],
        ['modalPriceTotal', 'priceTotal'],
        ['modalFinalDiscount', 'finalDiscount'],
        ['modalPayableAmount', 'payableAmount'],
        ['modalMode', 'mode'],
        ['modalType', 'type'],
        ['modalPaid', 'paid'],
        ['modalBankPaid', 'bankPaid'],
        ['modalBalance', 'balance']
    ];

    function getEl(id) {
        return document.getElementById(id);
    }

    function syncHiddenToModal() {
        syncPairs.forEach(function (pair) {
            var modalEl = getEl(pair[0]);
            var hiddenEl = getEl(pair[1]);
            if (!modalEl || !hiddenEl) return;
            if (hiddenEl.type === 'checkbox') {
                modalEl.checked = hiddenEl.checked;
            } else {
                modalEl.value = hiddenEl.value;
            }
            if (pair[0] === 'modalPaid' || pair[0] === 'modalBankPaid' || pair[0] === 'modalBalance') {
                modalEl.disabled = hiddenEl.disabled;
            }
        });
        syncQuotationBtnVisibility();
        syncSaveBtnState();
    }

    function syncModalToHidden(modalId, hiddenId) {
        var modalEl = getEl(modalId);
        var hiddenEl = getEl(hiddenId);
        if (!modalEl || !hiddenEl) return;
        if (hiddenEl.type === 'checkbox') {
            hiddenEl.checked = modalEl.checked;
        } else {
            hiddenEl.value = modalEl.value;
        }
    }

    function syncAllModalToHidden() {
        syncPairs.forEach(function (pair) {
            syncModalToHidden(pair[0], pair[1]);
        });
    }

    function syncQuotationBtnVisibility() {
        var mainDiv = getEl('quotationBtnDiv');
        var mainPrint = getEl('quotationPrintBtnDiv');
        var modalDiv = getEl('modalQuotationBtnDiv');
        var modalPrint = getEl('modalQuotationPrintBtnDiv');
        if (mainDiv && modalDiv) {
            modalDiv.style.display = mainDiv.style.display;
        }
        if (mainPrint && modalPrint) {
            modalPrint.style.display = mainPrint.style.display;
        }
    }

    function syncSaveBtnState() {
        var src = getEl('saveBillBtn');
        var dst = getEl('modalSaveBillBtn');
        if (!src || !dst) return;
        dst.disabled = src.disabled;
        dst.innerHTML = src.disabled
            ? src.innerHTML
            : '<i class="fa-regular fa-floppy-disk"></i> Save Bill';
    }

    var syncTimer = null;

    function startModalSyncTimer() {
        stopModalSyncTimer();
        syncHiddenToModal();
        syncTimer = setInterval(function () {
            syncHiddenToModal();
        }, 250);
    }

    function stopModalSyncTimer() {
        if (syncTimer) {
            clearInterval(syncTimer);
            syncTimer = null;
        }
    }

    function bindPaymentSync() {
        var modalMode = getEl('modalMode');
        if (modalMode) {
            modalMode.addEventListener('change', function () {
                syncModalToHidden('modalMode', 'mode');
                getEl('mode').dispatchEvent(new Event('change', { bubbles: true }));
                setTimeout(syncHiddenToModal, 50);
            });
        }

        var modalType = getEl('modalType');
        if (modalType) {
            modalType.addEventListener('change', function () {
                syncModalToHidden('modalType', 'type');
            });
        }

        ['modalPaid', 'modalBankPaid', 'modalBalance'].forEach(function (modalId) {
            var hiddenId = modalId.replace('modal', '').charAt(0).toLowerCase() + modalId.replace('modal', '').slice(1);
            /* modalPaid → paid, modalBankPaid → bankPaid, modalBalance → balance */
            var map = { modalPaid: 'paid', modalBankPaid: 'bankPaid', modalBalance: 'balance' };
            hiddenId = map[modalId];
            var modalEl = getEl(modalId);
            if (!modalEl) return;
            modalEl.addEventListener('input', function () {
                syncModalToHidden(modalId, hiddenId);
                var hiddenEl = getEl(hiddenId);
                if (hiddenEl && hiddenEl.oninput) {
                    hiddenEl.oninput();
                }
            });
        });
    }

    function bindSummarySync() {
        var extraDisc = getEl('modalFinalDiscount');
        if (extraDisc) {
            extraDisc.addEventListener('input', function () {
                if (typeof setDefaultValue === 'function') setDefaultValue(this);
                syncModalToHidden('modalFinalDiscount', 'finalDiscount');
                if (typeof updatePayableAmount === 'function') updatePayableAmount();
                setTimeout(syncHiddenToModal, 50);
            });
        }

        var attModal = getEl('modalAttenderId');
        if (attModal) {
            attModal.addEventListener('change', function () {
                syncModalToHidden('modalAttenderId', 'attenderId');
            });
        }
    }

    document.addEventListener('DOMContentLoaded', function () {
        bindPaymentSync();
        bindSummarySync();

        var checkoutModal = getEl('billCheckoutModal');
        if (checkoutModal) {
            checkoutModal.addEventListener('shown.bs.modal', startModalSyncTimer);
            checkoutModal.addEventListener('hidden.bs.modal', function () {
                stopModalSyncTimer();
                syncAllModalToHidden();
            });
        }

        /* Ctrl+S — save bill */
        document.addEventListener('keydown', function (e) {
            if ((e.ctrlKey || e.metaKey) && e.key === 's') {
                e.preventDefault();
                syncAllModalToHidden();
                var btn = getEl('saveBillBtn');
                if (btn && !btn.disabled) saveBill();
            }
        });

        /* Initial cart render */
        if (typeof renderPosCart === 'function') renderPosCart();
    });
})();
</script>
</body>
</html>
