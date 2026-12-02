-- BTL CÔNG NGHỆ ORACLE - NHÓM 6 - CNTTVA1 K65
-- FILE 02: 15 CÂU TRUY VẤN SQL TRÊN HỆ THỐNG 11 BẢNG

ALTER SESSION SET CONTAINER = freepdb1;
ALTER SESSION SET CURRENT_SCHEMA = ql_mubaohiem;

-- [NHÓM 1] Truy vấn cơ bản, lọc dữ liệu và sắp xếp (Câu 1 - 4)

-- Câu 1: Danh sách các sản phẩm mũ bảo hiểm thuộc hãng 'Royal Helmet' có giá bán từ 300.000 VNĐ trở lên
-- Kỹ thuật: Mệnh đề WHERE so sánh chuỗi và số học
SELECT sp.ma_mu, sp.ten_mu, sp.loai_kinh, sp.gia_ban, sp.so_luong_ton
FROM MU_SAN_PHAM sp
JOIN MU_THUONG_HIEU th ON sp.ma_th = th.ma_th
WHERE th.ten_th = 'Royal Helmet' AND sp.gia_ban >= 300000;

-- Câu 2: Tìm kiếm các khách hàng có địa chỉ thuộc quận 'Dong Da' hoặc 'Thanh Xuan'
-- Kỹ thuật: Toán tử LIKE kết hợp toán tử logic OR
SELECT ma_kh, ten_kh, so_dien_thoai, dia_chi
FROM MU_KHACH_HANG
WHERE dia_chi LIKE '%Dong Da%' OR dia_chi LIKE '%Thanh Xuan%';

-- Câu 3: Lọc các đơn hàng trong vòng 60 ngày gần đây có tổng tiền từ 500.000 VNĐ trở lên
-- Kỹ thuật: Lọc theo ngày với SYSDATE và sắp xếp ORDER BY giảm dần
SELECT ma_dh, ma_kh, ngay_dat, tong_tien, trang_thai
FROM MU_DON_HANG
WHERE ngay_dat >= SYSDATE - 60 AND tong_tien >= 500000
ORDER BY ngay_dat DESC;

-- Câu 4: Thống kê số lượng đơn hàng theo từng Phương thức thanh toán (Tiền mặt, VietQR, VNPAY, Thẻ ATM)
-- Kỹ thuật: GROUP BY trên bảng MU_THANH_TOAN kết hợp COUNT, SUM
SELECT phuong_thuc,
       COUNT(*)          AS so_luot_giao_dich,
       SUM(so_tien)      AS tong_tien_thanh_toan
FROM MU_THANH_TOAN
WHERE trang_thai_tt = 'THANH_CONG'
GROUP BY phuong_thuc
ORDER BY tong_tien_thanh_toan DESC;

-- [NHÓM 2] Truy vấn kết nối nhiều bảng (JOIN) (Câu 5 - 8)

-- Câu 5: Xem thông tin đơn hàng đầy đủ: Mã đơn, Khách hàng, Nhân viên duyệt đơn, Phương thức thanh toán
-- Kỹ thuật: JOIN 4 bảng (MU_DON_HANG, MU_KHACH_HANG, MU_NHAN_VIEN, MU_THANH_TOAN)
SELECT dh.ma_dh,
       kh.ten_kh,
       kh.so_dien_thoai AS sdt_khach,
       NVL(nv.ten_nv, 'Đơn online chưa duyệt') AS nhan_vien_duyet,
       dh.ngay_dat,
       dh.tong_tien,
       tt.phuong_thuc,
       tt.trang_thai_tt
FROM MU_DON_HANG dh
JOIN MU_KHACH_HANG kh ON dh.ma_kh = kh.ma_kh
LEFT JOIN MU_NHAN_VIEN nv ON dh.ma_nv = nv.ma_nv
LEFT JOIN MU_THANH_TOAN tt ON dh.ma_dh = tt.ma_dh
ORDER BY dh.ma_dh ASC;

-- Câu 6: Chi tiết sản phẩm bán ra kèm Danh mục kiểu dáng và Hãng sản xuất
-- Kỹ thuật: JOIN 4 bảng (MU_CHI_TIET, MU_SAN_PHAM, MU_DANH_MUC, MU_THUONG_HIEU)
SELECT ct.ma_dh,
       sp.ten_mu,
       dm.ten_dm   AS kieu_dang,
       th.ten_th   AS thuong_hieu,
       ct.so_luong,
       ct.don_gia,
       (ct.so_luong * ct.don_gia) AS thanh_tien
FROM MU_CHI_TIET ct
JOIN MU_SAN_PHAM sp ON ct.ma_mu = sp.ma_mu
JOIN MU_DANH_MUC dm ON sp.ma_dm = dm.ma_dm
JOIN MU_THUONG_HIEU th ON sp.ma_th = th.ma_th
ORDER BY ct.ma_dh ASC;

-- Câu 7: Bảng kê chi tiết các đợt nhập kho (Nhà cung cấp, thủ kho, tên mũ, giá nhập)
-- Kỹ thuật: JOIN 5 bảng phân hệ nhập kho
SELECT pn.ma_pn,
       ncc.ten_ncc,
       nv.ten_nv AS thu_kho_nhap,
       pn.ngay_nhap,
       sp.ten_mu,
       ctpn.so_luong_nhap,
       ctpn.gia_nhap,
       (ctpn.so_luong_nhap * ctpn.gia_nhap) AS tong_tien_nhap_hang
FROM MU_PHIEU_NHAP pn
JOIN MU_NHA_CUNG_CAP ncc ON pn.ma_ncc = ncc.ma_ncc
JOIN MU_NHAN_VIEN nv ON pn.ma_nv = nv.ma_nv
JOIN MU_CHI_TIET_PHIEU_NHAP ctpn ON pn.ma_pn = ctpn.ma_pn
JOIN MU_SAN_PHAM sp ON ctpn.ma_mu = sp.ma_mu
ORDER BY pn.ma_pn ASC;

-- Câu 8: Xuất bảng kê hóa đơn tổng hợp (kết nối 7 bảng)
-- Kỹ thuật: Kết hợp INNER JOIN và LEFT JOIN trên 7 bảng
SELECT dh.ma_dh,
       kh.ten_kh,
       NVL(nv.ten_nv, 'Tự đặt trực tuyến') AS nguoi_lap_don,
       TO_CHAR(dh.ngay_dat, 'DD/MM/YYYY') AS ngay_dat_hang,
       sp.ten_mu,
       th.ten_th,
       ct.so_luong,
       ct.don_gia,
       (ct.so_luong * ct.don_gia) AS thanh_tien,
       tt.phuong_thuc
FROM MU_DON_HANG dh
JOIN MU_KHACH_HANG kh ON dh.ma_kh = kh.ma_kh
LEFT JOIN MU_NHAN_VIEN nv ON dh.ma_nv = nv.ma_nv
JOIN MU_CHI_TIET ct ON dh.ma_dh = ct.ma_dh
JOIN MU_SAN_PHAM sp ON ct.ma_mu = sp.ma_mu
JOIN MU_THUONG_HIEU th ON sp.ma_th = th.ma_th
LEFT JOIN MU_THANH_TOAN tt ON dh.ma_dh = tt.ma_dh
WHERE ROWNUM <= 20;


-- [NHÓM 3] Gom nhóm và thống kê doanh thu, lợi nhuận (Câu 9 - 12)


-- Câu 9: Thống kê Tổng số lượng bán và Doanh thu theo từng Thương hiệu (Royal, Andes, Asia, GRS, HJC)
-- Kỹ thuật: GROUP BY theo bảng thương hiệu, hàm SUM, COUNT
SELECT th.ten_th,
       th.xuat_xu,
       COUNT(DISTINCT sp.ma_mu)           AS so_mau_dang_kinh_doanh,
       NVL(SUM(ct.so_luong), 0)           AS tong_chiec_da_ban,
       NVL(SUM(ct.so_luong * ct.don_gia), 0) AS tong_doanh_thu
FROM MU_THUONG_HIEU th
JOIN MU_SAN_PHAM sp ON th.ma_th = sp.ma_th
LEFT JOIN MU_CHI_TIET ct ON sp.ma_mu = ct.ma_mu
GROUP BY th.ten_th, th.xuat_xu
ORDER BY tong_doanh_thu DESC;

-- Câu 10: Thống kê doanh số, giá vốn và lợi nhuận gộp theo từng danh mục kiểu dáng mũ
-- Kỹ thuật: Lợi nhuận = (Đơn giá bán - Giá nhập trung bình) * Số lượng bán
SELECT dm.ten_dm AS kieu_dang_mu,
       NVL(SUM(ct.so_luong), 0) AS so_luong_ban,
       NVL(SUM(ct.so_luong * ct.don_gia), 0) AS doanh_thu_ban,
       NVL(SUM(ct.so_luong * ctpn.gia_nhap_tb), 0) AS tong_tien_von,
       NVL(SUM(ct.so_luong * (ct.don_gia - ctpn.gia_nhap_tb)), 0) AS loi_nhuan_gop
FROM MU_DANH_MUC dm
JOIN MU_SAN_PHAM sp ON dm.ma_dm = sp.ma_dm
LEFT JOIN MU_CHI_TIET ct ON sp.ma_mu = ct.ma_mu
LEFT JOIN (
    SELECT ma_mu, AVG(gia_nhap) AS gia_nhap_tb
    FROM MU_CHI_TIET_PHIEU_NHAP
    GROUP BY ma_mu
) ctpn ON sp.ma_mu = ctpn.ma_mu
GROUP BY dm.ten_dm
ORDER BY loi_nhuan_gop DESC;

-- Câu 11: Khách hàng thân thiết có tổng giá trị chi tiêu từ 800.000 VNĐ trở lên (dùng HAVING)
-- Kỹ thuật: GROUP BY khách hàng và lọc sau khi nhóm bằng mệnh đề HAVING
SELECT kh.ma_kh,
       kh.ten_kh,
       kh.so_dien_thoai,
       COUNT(dh.ma_dh)       AS so_don_da_mua,
       SUM(dh.tong_tien)     AS tong_tien_chi_tieu
FROM MU_DON_HANG dh
JOIN MU_KHACH_HANG kh ON dh.ma_kh = kh.ma_kh
GROUP BY kh.ma_kh, kh.ten_kh, kh.so_dien_thoai
HAVING SUM(dh.tong_tien) >= 800000
ORDER BY tong_tien_chi_tieu DESC;

-- Câu 12: Thống kê hiệu suất bán hàng: Số đơn hàng đã chốt và Tổng doanh số của từng nhân viên
-- Kỹ thuật: LEFT JOIN giữa bảng nhân viên và đơn hàng, sắp xếp theo doanh thu giảm dần
SELECT nv.ma_nv,
       nv.ten_nv,
       nv.chuc_vu,
       COUNT(dh.ma_dh)           AS so_don_da_xu_ly,
       NVL(SUM(dh.tong_tien), 0) AS tong_doanh_so_chot
FROM MU_NHAN_VIEN nv
LEFT JOIN MU_DON_HANG dh ON nv.ma_nv = dh.ma_nv
GROUP BY nv.ma_nv, nv.ten_nv, nv.chuc_vu
ORDER BY tong_doanh_so_chot DESC;


-- [NHÓM 4] Truy vấn lồng nhau (Subquery) (Câu 13 - 15)

-- Câu 13: Lấy danh sách sản phẩm có giá bán cao hơn mức giá bán trung bình của toàn bộ cửa hàng
-- Kỹ thuật: Subquery vô hướng (Scalar Subquery) với hàm AVG
SELECT sp.ma_mu, sp.ten_mu, th.ten_th, sp.gia_ban
FROM MU_SAN_PHAM sp
JOIN MU_THUONG_HIEU th ON sp.ma_th = th.ma_th
WHERE sp.gia_ban > (SELECT AVG(gia_ban) FROM MU_SAN_PHAM)
ORDER BY sp.gia_ban DESC;

-- Câu 14: Tìm Nhà cung cấp có tổng giá trị hàng đã giao cho cửa hàng lớn nhất hệ thống
-- Kỹ thuật: Subquery lồng trong mệnh đề WHERE tìm MAX tổng tiền nhập
SELECT ncc.ma_ncc, ncc.ten_ncc, ncc.so_dien_thoai, SUM(pn.tong_tien_nhap) AS tong_gia_tri_cung_cap
FROM MU_NHA_CUNG_CAP ncc
JOIN MU_PHIEU_NHAP pn ON ncc.ma_ncc = pn.ma_ncc
GROUP BY ncc.ma_ncc, ncc.ten_ncc, ncc.so_dien_thoai
HAVING SUM(pn.tong_tien_nhap) = (
    SELECT MAX(tong_nhap)
    FROM (
        SELECT SUM(tong_tien_nhap) AS tong_nhap
        FROM MU_PHIEU_NHAP
        GROUP BY ma_ncc
    )
);

-- Câu 15: Tìm các sản phẩm đã nhập kho nhưng chưa bán được chiếc nào
-- Kỹ thuật: Subquery tương quan sử dụng NOT EXISTS
SELECT sp.ma_mu, sp.ten_mu, th.ten_th, sp.gia_ban, sp.so_luong_ton
FROM MU_SAN_PHAM sp
JOIN MU_THUONG_HIEU th ON sp.ma_th = th.ma_th
WHERE NOT EXISTS (
    SELECT 1
    FROM MU_CHI_TIET ct
    WHERE ct.ma_mu = sp.ma_mu
);
