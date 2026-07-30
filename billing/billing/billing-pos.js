/* POS-style product picker for billing — uses existing billing.js save/add APIs */
let posCart = [];
let posSelectedCategoryId = null;
let posAllProducts = [];

document.addEventListener('DOMContentLoaded', function () {
    loadPosCategories();
    loadPosProducts();
    initMenuSearch();
    initMobileCartToggle();
});

function isMobileCartView() {
    return window.innerWidth <= 900;
}

function initMobileCartToggle() {
    var panel = document.getElementById('posCartPanel');
    var header = document.getElementById('cartHeaderToggle');
    if (!panel || !header) return;

    var cartExpandedByUser = false;

    function applyCartCollapseState() {
        if (!isMobileCartView()) {
            panel.classList.remove('cart-collapsed');
            header.setAttribute('aria-expanded', 'true');
            cartExpandedByUser = false;
            return;
        }
        if (!cartExpandedByUser) {
            panel.classList.add('cart-collapsed');
            header.setAttribute('aria-expanded', 'false');
        }
    }

    function toggleCartPanel() {
        if (!isMobileCartView()) return;
        var collapsed = panel.classList.toggle('cart-collapsed');
        cartExpandedByUser = !collapsed;
        header.setAttribute('aria-expanded', collapsed ? 'false' : 'true');
    }

    applyCartCollapseState();

    header.addEventListener('click', toggleCartPanel);
    header.addEventListener('keydown', function (e) {
        if (e.key === 'Enter' || e.key === ' ') {
            e.preventDefault();
            toggleCartPanel();
        }
    });

    window.addEventListener('resize', applyCartCollapseState);
}

function initMenuSearch() {
    const menuSearch = document.getElementById('menuSearch');
    if (!menuSearch) return;
    menuSearch.addEventListener('input', function () {
        renderProductGrid(this.value.trim().toLowerCase());
    });
}

function loadPosCategories() {
    $.ajax({
        url: contextPath + '/cafeOrder/order/getCategories.jsp',
        success: function (html) {
            const bar = document.getElementById('categoryBar');
            if (!bar) return;
            let out = '<button type="button" class="cat-pill active" data-cat="" onclick="selectPosCategory(null, this)">All</button>';
            const temp = document.createElement('div');
            temp.innerHTML = html;
            temp.querySelectorAll('button').forEach(function (btn) {
                const onclick = btn.getAttribute('onclick') || '';
                const match = onclick.match(/selectCategory\((\d+)\)/);
                if (!match) return;
                const id = match[1];
                const name = btn.textContent.trim();
                out += '<button type="button" class="cat-pill" data-cat="' + id + '" onclick="selectPosCategory(' + id + ', this)">' + escapeHtml(name) + '</button>';
            });
            bar.innerHTML = out;
        },
        error: function () {
            const bar = document.getElementById('categoryBar');
            if (bar) bar.innerHTML = '<span class="text-danger small">Could not load categories</span>';
        }
    });
}

function selectPosCategory(categoryId, btn) {
    posSelectedCategoryId = categoryId;
    document.querySelectorAll('.cat-pill').forEach(function (el) { el.classList.remove('active'); });
    if (btn) btn.classList.add('active');
    loadPosProducts(categoryId);
}

function loadPosProducts(categoryId) {
    let url = contextPath + '/billing/getPosProducts.jsp';
    if (categoryId !== null && categoryId !== undefined && categoryId !== '') {
        url += '?category_id=' + categoryId;
    }
    const grid = document.getElementById('productGrid');
    if (grid) grid.innerHTML = '<div class="pos-loading"><i class="fa-solid fa-spinner fa-spin"></i> Loading products…</div>';

    $.ajax({
        url: url,
        dataType: 'json',
        success: function (data) {
            if (!Array.isArray(data)) {
                posAllProducts = [];
            } else {
                posAllProducts = data.map(function (item) {
                    return {
                        id: parseInt(item.id, 10),
                        name: item.name || '',
                        code: item.code || '',
                        price: parseFloat(item.price) || 0,
                        stock: parseFloat(item.stock) || 0
                    };
                });
            }
            const searchVal = (document.getElementById('menuSearch') || {}).value || '';
            renderProductGrid(searchVal.trim().toLowerCase());
        },
        error: function () {
            if (grid) grid.innerHTML = '<div class="pos-empty">Could not load products</div>';
        }
    });
}

function formatProductStock(stock) {
    const qty = parseFloat(stock) || 0;
    if (qty <= 0) {
        return { text: 'Out of stock', cls: 'out' };
    }
    if (qty <= 5) {
        return { text: 'Stock: ' + formatStockQty(qty), cls: 'low' };
    }
    return { text: 'Stock: ' + formatStockQty(qty), cls: 'ok' };
}

function formatStockQty(qty) {
    const n = parseFloat(qty) || 0;
    return (Math.abs(n - Math.round(n)) < 0.001) ? String(Math.round(n)) : n.toFixed(2);
}

function renderProductGrid(searchTerm) {
    const grid = document.getElementById('productGrid');
    if (!grid) return;

    let list = posAllProducts;
    if (searchTerm) {
        list = list.filter(function (p) {
            return p.name.toLowerCase().indexOf(searchTerm) >= 0
                || (p.code && p.code.toLowerCase().indexOf(searchTerm) >= 0);
        });
    }

    if (list.length === 0) {
        grid.innerHTML = '<div class="pos-empty"><i class="fa-solid fa-utensils"></i><p>No products found</p></div>';
        return;
    }

    grid.innerHTML = list.map(function (p) {
        const cartItem = posCart.find(function (c) { return c.id === p.id; });
        const qty = cartItem ? cartItem.qty : 0;
        const selected = qty > 0 ? ' selected' : '';
        const badge = qty > 0 ? '<span class="prod-badge">' + qty + '</span>' : '';
        const stockInfo = formatProductStock(p.stock);
        return '<div class="prod-card' + selected + '" onclick="addToPosCart(' + p.id + ')">' +
            badge +
            '<div class="prod-icon"><i class="fa-solid fa-utensils"></i></div>' +
            '<div class="prod-name">' + escapeHtml(p.name) + '</div>' +
            '<div class="prod-price">\u20b9' + p.price.toFixed(2) + '</div>' +
            '<div class="prod-stock ' + stockInfo.cls + '">' + escapeHtml(stockInfo.text) + '</div>' +
            '</div>';
    }).join('');
}

function addToPosCart(productId) {
    const product = posAllProducts.find(function (p) { return p.id === productId; });
    if (!product) return;

    let item = posCart.find(function (c) { return c.id === productId; });
    if (item) {
        item.qty += 1;
    } else {
        posCart.push({
            id: product.id,
            name: product.name,
            code: product.code,
            price: product.price,
            qty: 1
        });
    }
    renderPosCart();
    renderProductGrid(((document.getElementById('menuSearch') || {}).value || '').trim().toLowerCase());
}

function setPosCartQty(productId, qty) {
    qty = parseFloat(qty);
    if (isNaN(qty) || qty <= 0) {
        removeFromPosCart(productId);
        return;
    }
    const item = posCart.find(function (c) { return c.id === productId; });
    if (item) {
        item.qty = qty;
        renderPosCart();
        renderProductGrid(((document.getElementById('menuSearch') || {}).value || '').trim().toLowerCase());
    }
}

function changePosCartQty(productId, delta) {
    const item = posCart.find(function (c) { return c.id === productId; });
    if (!item) return;
    item.qty += delta;
    if (item.qty <= 0) {
        removeFromPosCart(productId);
    } else {
        renderPosCart();
        renderProductGrid(((document.getElementById('menuSearch') || {}).value || '').trim().toLowerCase());
    }
}

function removeFromPosCart(productId) {
    posCart = posCart.filter(function (c) { return c.id !== productId; });
    renderPosCart();
    renderProductGrid(((document.getElementById('menuSearch') || {}).value || '').trim().toLowerCase());
}

function renderPosCart() {
    const container = document.getElementById('cartItems');
    const countEl = document.getElementById('cartCount');
    const totalEl = document.getElementById('cartTotal');
    if (!container) return;

    let total = 0;
    let itemCount = 0;

    if (posCart.length === 0) {
        container.innerHTML = '<div class="cart-empty"><i class="fa-solid fa-basket-shopping"></i><p>No items selected</p></div>';
    } else {
        container.innerHTML = posCart.map(function (item) {
            const lineTotal = item.qty * item.price;
            total += lineTotal;
            itemCount += item.qty;
            return '<div class="cart-item">' +
                '<button type="button" class="cart-remove" onclick="removeFromPosCart(' + item.id + ')" title="Remove"><i class="fa-solid fa-xmark"></i></button>' +
                '<div class="cart-item-info">' +
                    '<div class="cart-item-name">' + escapeHtml(item.name) + '</div>' +
                    '<div class="cart-item-unit">\u20b9' + item.price.toFixed(2) + ' each</div>' +
                '</div>' +
                '<div class="cart-qty-wrap">' +
                    '<button type="button" class="qty-btn qty-minus" onclick="changePosCartQty(' + item.id + ', -1)">-</button>' +
                    '<input type="number" class="qty-inp" value="' + item.qty + '" min="1" step="1" ' +
                        'onchange="setPosCartQty(' + item.id + ', this.value)" ' +
                        'onclick="event.stopPropagation(); this.select();">' +
                    '<button type="button" class="qty-btn qty-plus" onclick="changePosCartQty(' + item.id + ', 1)">+</button>' +
                '</div>' +
                '<div class="cart-line-total">\u20b9' + lineTotal.toFixed(2) + '</div>' +
            '</div>';
        }).join('');
    }

    if (countEl) {
        countEl.textContent = itemCount === 1 ? '1 item' : itemCount + ' items';
    }
    if (totalEl) {
        totalEl.textContent = '\u20b9' + total.toFixed(2);
    }
}

function fetchProductDetailsForPos(name) {
    return $.ajax({
        url: contextPath + '/billing/productDetails.jsp',
        type: 'GET',
        dataType: 'json',
        data: { productName: name, priceCategory: 3 }
    });
}

function continueToBill() {
    if (posCart.length === 0) {
        Swal.fire({ icon: 'warning', title: 'No items', text: 'Please select at least one product.', timer: 2000, showConfirmButton: false });
        return;
    }

    const btn = document.getElementById('continueBillBtn');
    if (btn) {
        btn.disabled = true;
        btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Loading…';
    }

    clearBill();

    const chain = posCart.reduce(function (promise, cartItem) {
        return promise.then(function () {
            return fetchProductDetailsForPos(cartItem.name).then(function (data) {
                if (data.error) {
                    return $.Deferred().reject(data.error).promise();
                }
                const price = parseFloat(data.mrp) || cartItem.price;
                const qty = cartItem.qty;
                const subtotal = price * qty;
                addProductToBillTable({
                    productId: parseInt(data.id, 10),
                    code: data.code || cartItem.code || '',
                    productName: data.name || cartItem.name,
                    qty: qty,
                    price: price,
                    discount: 0,
                    total: subtotal,
                    batchId: parseInt(data.batchId, 10) || 0,
                    commission: parseFloat(data.commission || 0)
                });
            });
        });
    }, $.Deferred().resolve().promise());

    chain.done(function () {
        renderModalBillItems();
        const payable = parseFloat(document.getElementById('payableAmount').value) || 0;
        if (typeof updatePaymentFields === 'function') {
            updatePaymentFields(payable);
        }
        const modalEl = document.getElementById('billCheckoutModal');
        if (modalEl) {
            bootstrap.Modal.getOrCreateInstance(modalEl).show();
        }
    }).fail(function (err) {
        Swal.fire({ icon: 'error', title: 'Error', text: 'Could not load product details. ' + (err || '') });
    }).always(function () {
        if (btn) {
            btn.disabled = false;
            btn.innerHTML = '<i class="fa-solid fa-circle-check"></i> Continue to Bill';
        }
    });
}

function renderModalBillItems() {
    const container = document.getElementById('modalBillItems');
    if (!container) return;

    const rows = document.querySelectorAll('#billBody .bill-item-row, #billBody .item-row');
    if (rows.length === 0) {
        container.innerHTML = '<div class="modal-empty-items">No items in bill</div>';
        return;
    }

    let html = '';
    rows.forEach(function (row) {
        const rowId = row.id.replace('row', '');
        const name = row.querySelector('td[data-name]') ? row.querySelector('td[data-name]').textContent : '';
        const price = parseFloat(row.dataset.price) || 0;
        const qty = parseFloat(row.dataset.quantity) || 1;
        const total = parseFloat(row.dataset.total) || (price * qty);
        html += '<div class="modal-bill-item">' +
            '<div class="modal-item-info">' +
                '<div class="modal-item-name">' + escapeHtml(name) + '</div>' +
                '<div class="modal-item-unit">\u20b9' + price.toFixed(2) + ' each</div>' +
            '</div>' +
            '<div class="cart-qty-wrap">' +
                '<button type="button" class="qty-btn qty-minus" onclick="changeModalBillQty(' + rowId + ', -1)">-</button>' +
                '<input type="number" class="qty-inp" value="' + qty + '" min="1" step="1" ' +
                    'onchange="setModalBillQty(' + rowId + ', this.value)" onclick="this.select();">' +
                '<button type="button" class="qty-btn qty-plus" onclick="changeModalBillQty(' + rowId + ', 1)">+</button>' +
            '</div>' +
            '<div class="modal-item-total">\u20b9' + total.toFixed(2) + '</div>' +
            '<button type="button" class="cart-remove" onclick="removeModalBillItem(' + rowId + ')" title="Remove"><i class="fa-solid fa-xmark"></i></button>' +
        '</div>';
    });
    container.innerHTML = html;
}

function changeModalBillQty(rowId, delta) {
    const row = document.getElementById('row' + rowId);
    if (!row) return;
    const current = parseFloat(row.dataset.quantity) || 1;
    setModalBillQty(rowId, current + delta);
}

function setModalBillQty(rowId, newQty) {
    newQty = parseFloat(newQty);
    if (isNaN(newQty) || newQty <= 0) {
        removeModalBillItem(rowId);
        return;
    }
    updateBillRowQty(rowId, newQty);
    renderModalBillItems();
    const payable = parseFloat(document.getElementById('payableAmount').value) || 0;
    if (typeof updatePaymentFields === 'function') {
        updatePaymentFields(payable);
    }
}

function removeModalBillItem(rowId) {
    if (typeof removeProduct === 'function') {
        removeProduct(parseInt(rowId, 10));
    }
    renderModalBillItems();
    const payable = parseFloat(document.getElementById('payableAmount').value) || 0;
    if (typeof updatePaymentFields === 'function') {
        updatePaymentFields(payable);
    }
}

function updateBillRowQty(rowId, newQty) {
    const row = document.getElementById('row' + rowId);
    if (!row) return;

    const oldQty = parseFloat(row.dataset.quantity) || 0;
    const price = parseFloat(row.dataset.price) || 0;
    const productId = parseInt(row.dataset.productId, 10);
    const oldSubtotal = parseFloat(row.dataset.subtotal) || 0;
    const rowDiscount = parseFloat(row.dataset.discount) || 0;
    const oldCommission = parseFloat(row.dataset.commissionAmount) || 0;
    const oldTotal = parseFloat(row.dataset.total) || 0;

    const newSubtotal = newQty * price;
    const commissionPerUnit = parseFloat(row.dataset.commission || 0);
    const isEligible = document.getElementById('isCommission') && document.getElementById('isCommission').checked;
    const newCommission = isEligible ? commissionPerUnit * newQty : 0;
    const newTotal = newSubtotal - rowDiscount - newCommission;

    if (productId && productQuantitiesInBill[productId] !== undefined) {
        productQuantitiesInBill[productId] = (productQuantitiesInBill[productId] || 0) - oldQty + newQty;
    }

    subtotal = subtotal - oldSubtotal + newSubtotal;
    totalCommission = totalCommission - oldCommission + newCommission;
    grandTotal = grandTotal - oldTotal + newTotal;

    row.dataset.quantity = newQty;
    row.dataset.qty = newQty;
    row.dataset.subtotal = newSubtotal;
    row.dataset.total = newTotal;
    row.dataset.commissionAmount = newCommission;

    const qtyCell = row.querySelector('td:nth-child(4)');
    if (qtyCell) qtyCell.textContent = newQty;
    const commCell = row.querySelector('td:nth-child(7)');
    if (commCell) commCell.textContent = '\u20b9' + newCommission.toFixed(3);
    const totalCell = row.querySelector('.row-total');
    if (totalCell) totalCell.textContent = '\u20b9' + newTotal.toFixed(3);

    updateTotals();
    updatePayableAmount();
}

function escapeHtml(str) {
    if (!str) return '';
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;');
}
