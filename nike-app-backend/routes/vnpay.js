const express = require('express');
const router = express.Router();
const moment = require('moment');
const qs = require('qs');
const crypto = require('crypto');
const Order = require('../models/Order');

// Sandbox Test Config của VNPay
const vnp_TmnCode = "8NDSN0QD";
const vnp_HashSecret = "EOWHNYUVDNJUKUXYJCTXZXTHPWEQJLZF";
const vnp_Url = "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html";

// Hàm sort Param để băm SHA512 theo chuẩn VNPay
function sortObject(obj) {
	let sorted = {};
	let str = [];
	let key;
	for (key in obj){
		if (obj.hasOwnProperty(key)) {
		str.push(encodeURIComponent(key));
		}
	}
	str.sort();
    for (key = 0; key < str.length; key++) {
        sorted[str[key]] = encodeURIComponent(obj[str[key]]).replace(/%20/g, "+");
    }
    return sorted;
}

// 1. TẠO URL THANH TOÁN (Cho Flutter gọi)
router.post('/create_payment_url', function (req, res, next) {
    let ipAddr = req.headers['x-forwarded-for'] ||
        req.connection.remoteAddress ||
        req.socket.remoteAddress ||
        req.connection.socket.remoteAddress;

    let date = new Date();
    let createDate = moment(date).format('YYYYMMDDHHmmss');

    const orderId = req.body.orderId;
    const amount = req.body.amount;
    
    if (!orderId || !amount) {
        return res.status(400).json({message: "Thiếu mã Order hoặc Số tiền"});
    }

    let tmnCode = vnp_TmnCode;
    let secretKey = vnp_HashSecret;
    let vnpUrl = vnp_Url;
    
    // Tạo Return URL trỏ về lại server này (dùng Host header từ điện thoại gọi lên)
    const host = req.get('host');
    let returnUrl = `http://${host}/api/vnpay/vnpay_return`;

    let vnp_Params = {};
    vnp_Params['vnp_Version'] = '2.1.0';
    vnp_Params['vnp_Command'] = 'pay';
    vnp_Params['vnp_TmnCode'] = tmnCode;
    vnp_Params['vnp_Amount'] = amount * 100; // VNPay thu x100
    vnp_Params['vnp_CurrCode'] = 'VND';
    vnp_Params['vnp_TxnRef'] = orderId; 
    vnp_Params['vnp_OrderInfo'] = 'Thanh toan giay Nike: ' + orderId;
    vnp_Params['vnp_OrderType'] = 'other';
    vnp_Params['vnp_Locale'] = 'vn';
    vnp_Params['vnp_ReturnUrl'] = returnUrl;
    vnp_Params['vnp_IpAddr'] = ipAddr;
    vnp_Params['vnp_CreateDate'] = createDate;

    vnp_Params = sortObject(vnp_Params);

    let signData = qs.stringify(vnp_Params, { encode: false });
    let hmac = crypto.createHmac("sha512", secretKey);
    let signed = hmac.update(new Buffer.from(signData, 'utf-8')).digest("hex"); 
    vnp_Params['vnp_SecureHash'] = signed;
    vnpUrl += '?' + qs.stringify(vnp_Params, { encode: false });

    res.status(200).json({ url: vnpUrl });
});

// 2. HỨNG KẾT QUẢ TỪ VNPAY
router.get('/vnpay_return', async function (req, res, next) {
    let vnp_Params = req.query;
    let secureHash = vnp_Params['vnp_SecureHash'];

    delete vnp_Params['vnp_SecureHash'];
    delete vnp_Params['vnp_SecureHashType'];

    vnp_Params = sortObject(vnp_Params);
    let secretKey = vnp_HashSecret;
    let signData = qs.stringify(vnp_Params, { encode: false });
    let hmac = crypto.createHmac("sha512", secretKey);
    let signed = hmac.update(new Buffer.from(signData, 'utf-8')).digest("hex");     

    if(secureHash === signed){
        const orderId = vnp_Params['vnp_TxnRef'];
        const rspCode = vnp_Params['vnp_ResponseCode'];
        
        if (rspCode === '00') {
            // Cập nhật DB trạng thái thành Đã Trả Tiền 
            try {
               await Order.findByIdAndUpdate(orderId, { status: 'Shipping' }); 
            } catch(e) { console.log(e); }

            res.send(`
              <div style="display:flex; flex-direction:column; justify-content:center; align-items:center; height:100vh; background-color:#f1f5f9; font-family: sans-serif;">
                 <h1 style="color: #10B981; font-size: 32px">Giao dịch thành công! 🎉</h1>
                 <p style="color: #64748B; font-size: 18px; margin-bottom: 30px">Đơn hàng của bạn đã được nhận thanh toán.</p>
                 <button onclick="window.close()" style="padding: 14px 28px; font-size: 16px; background: black; color: white; border: none; border-radius: 12px; cursor: pointer; font-weight: bold;">Đóng màn hình này & Quay lại App</button>
              </div>
            `);
        }
        else {
            try {
                // Huỷ đơn
                await Order.findByIdAndUpdate(orderId, { status: 'Cancelled' }); 
             } catch(e) {}
             
            res.send(`
            <div style="display:flex; flex-direction:column; justify-content:center; align-items:center; height:100vh; background-color:#f1f5f9; font-family: sans-serif;">
               <h1 style="color: #EF4444; font-size: 32px">Giao dịch bị hủy! ❌</h1>
               <p style="color: #64748B; font-size: 18px; margin-bottom: 30px">Bạn đã hủy thanh toán hoặc nhập sai thẻ.</p>
               <button onclick="window.close()" style="padding: 14px 28px; font-size: 16px; background: black; color: white; border: none; border-radius: 12px; cursor: pointer; font-weight: bold;">Đóng trang này</button>
            </div>
          `);
        }
    } else {
        res.send('<h1 style="color: red; text-align: center">Chuỗi bảo mật VNPay không khớp (Checksum fail)</h1>');
    }
});

module.exports = router;
