-- BTL CONG NGHE ORACLE - NHOM 6 - CNTTVA1 K65
-- De tai: He thong Quan ly Ban Mu Bao Hiem
-- File 01: Tao Tablespace, User, 11 bang du lieu, du lieu mau, Index va View

-- [PHAN 0] Don dep du lieu cu (neu co) va tao Tablespace, User moi


ALTER SESSION SET CONTAINER = freepdb1;

-- 0.1. Tạo Tablespace riêng cho đề tài (nếu chưa có)
BEGIN
    EXECUTE IMMEDIATE '
    CREATE SMALLFILE TABLESPACE TBS_MUBAOHIEM
        DATAFILE ''tbs_mubaohiem01.dbf'' SIZE 50M
        AUTOEXTEND ON NEXT 10M MAXSIZE 500M
        DEFAULT STORAGE (INITIAL 1M NEXT 1M MINEXTENTS 1 MAXEXTENTS UNLIMITED)
        ONLINE';
EXCEPTION
    WHEN OTHERS THEN
        NULL; -- Đã tồn tại thì bỏ qua
END;
/

-- 0.2. Tạo User (Schema) quản trị đề tài (nếu chưa có)
BEGIN
    EXECUTE IMMEDIATE '
    CREATE USER ql_mubaohiem IDENTIFIED BY "MuBaoHiem2026"
        DEFAULT TABLESPACE TBS_MUBAOHIEM
        TEMPORARY TABLESPACE TEMP
        QUOTA UNLIMITED ON TBS_MUBAOHIEM';
EXCEPTION
    WHEN OTHERS THEN
        NULL; -- Đã tồn tại thì bỏ qua
END;
/

GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE VIEW TO ql_mubaohiem;
GRANT CREATE PROCEDURE, CREATE TRIGGER, UNLIMITED TABLESPACE TO ql_mubaohiem;
COMMIT;

ALTER SESSION SET CURRENT_SCHEMA = ql_mubaohiem;

-- 0.3. Xóa các View cũ (nếu có)
BEGIN EXECUTE IMMEDIATE 'DROP VIEW V_HOA_DON'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW V_BAO_CAO_DOANH_THU_LOI_NHUAN'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW V_HIEU_SUAT_NHAN_VIEN'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP VIEW V_TON_KHO_SAN_PHAM'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- 0.4. Xóa toàn bộ các bảng cũ sạch sẽ theo đúng thứ tự phụ thuộc
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_CHI_TIET_PHIEU_NHAP CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_PHIEU_NHAP           CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_NHA_CUNG_CAP         CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_THANH_TOAN           CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_CHI_TIET             CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_DON_HANG             CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_SAN_PHAM             CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_NHAN_VIEN            CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_KHACH_HANG           CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_THUONG_HIEU          CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE MU_DANH_MUC             CASCADE CONSTRAINTS PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/


-- [PHAN 1] Tao cau truc 11 bang du lieu va cac rang buoc (PK, FK, CHECK, UNIQUE)

-- 1. Danh muc kieu dang mu bao hiem
CREATE TABLE MU_DANH_MUC (
    ma_dm       NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ten_dm      VARCHAR2(100) NOT NULL,
    quy_chuan   VARCHAR2(50)  DEFAULT 'QCVN 2:2008/BKHCN' NOT NULL,
    mo_ta       VARCHAR2(255),
    CONSTRAINT PK_MU_DANH_MUC PRIMARY KEY (ma_dm),
    CONSTRAINT UQ_TEN_DANH_MUC UNIQUE (ten_dm)
);

-- -------------------------------------------------------
-- 2. Bảng MU_THUONG_HIEU: Các hãng sản xuất mũ bảo hiểm
-- -------------------------------------------------------
CREATE TABLE MU_THUONG_HIEU (
    ma_th       NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ten_th      VARCHAR2(100) NOT NULL,
    xuat_xu     VARCHAR2(50)  DEFAULT 'Việt Nam' NOT NULL,
    email_hang  VARCHAR2(100),
    CONSTRAINT PK_MU_THUONG_HIEU PRIMARY KEY (ma_th),
    CONSTRAINT UQ_TEN_THUONG_HIEU UNIQUE (ten_th)
);

-- -------------------------------------------------------
-- 3. Bảng MU_SAN_PHAM: Danh mục sản phẩm mũ bảo hiểm
-- -------------------------------------------------------
CREATE TABLE MU_SAN_PHAM (
    ma_mu        NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ma_dm        NUMBER        NOT NULL,
    ma_th        NUMBER        NOT NULL,
    ten_mu       VARCHAR2(120) NOT NULL,
    loai_kinh    VARCHAR2(20)  DEFAULT 'Có kính' NOT NULL,
    gia_ban      NUMBER(10, 0) NOT NULL,
    so_luong_ton NUMBER(6, 0)  DEFAULT 0 NOT NULL,
    CONSTRAINT PK_MU_SAN_PHAM   PRIMARY KEY (ma_mu),
    CONSTRAINT FK_SP_DANH_MUC   FOREIGN KEY (ma_dm) REFERENCES MU_DANH_MUC(ma_dm),
    CONSTRAINT FK_SP_THUONG_HIEU FOREIGN KEY (ma_th) REFERENCES MU_THUONG_HIEU(ma_th),
    CONSTRAINT CHK_LOAI_KINH    CHECK (loai_kinh IN ('Có kính', 'Không kính', 'Kính âm', 'Kính đôi')),
    CONSTRAINT CHK_GIA_BAN      CHECK (gia_ban > 0),
    CONSTRAINT CHK_SO_LUONG_TON CHECK (so_luong_ton >= 0)
);

-- -------------------------------------------------------
-- 4. Bảng MU_KHACH_HANG: Quản lý khách hàng
-- -------------------------------------------------------
CREATE TABLE MU_KHACH_HANG (
    ma_kh         NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ten_kh        VARCHAR2(100) NOT NULL,
    so_dien_thoai VARCHAR2(15)  NOT NULL,
    dia_chi       VARCHAR2(200),
    ngay_dang_ky  DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_MU_KHACH_HANG PRIMARY KEY (ma_kh),
    CONSTRAINT UQ_SDT_KH        UNIQUE (so_dien_thoai),
    CONSTRAINT CHK_SDT_KH_FMT   CHECK (REGEXP_LIKE(so_dien_thoai, '^0[0-9]{9}$'))
);

-- -------------------------------------------------------
-- 5. Bảng MU_NHAN_VIEN: Quản lý nhân sự cửa hàng
-- -------------------------------------------------------
CREATE TABLE MU_NHAN_VIEN (
    ma_nv         NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ten_nv        VARCHAR2(100) NOT NULL,
    so_dien_thoai VARCHAR2(15)  NOT NULL,
    chuc_vu       VARCHAR2(50)  DEFAULT 'Nhân viên bán hàng' NOT NULL,
    luong_co_ban  NUMBER(10, 0) DEFAULT 7000000 NOT NULL,
    ngay_vao_lam  DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_MU_NHAN_VIEN  PRIMARY KEY (ma_nv),
    CONSTRAINT UQ_SDT_NV        UNIQUE (so_dien_thoai),
    CONSTRAINT CHK_SDT_NV_FMT   CHECK (REGEXP_LIKE(so_dien_thoai, '^0[0-9]{9}$')),
    CONSTRAINT CHK_LUONG_CB     CHECK (luong_co_ban > 0)
);

-- -------------------------------------------------------
-- 6. Bảng MU_DON_HANG: Đơn hàng bán lẻ (Master)
-- -------------------------------------------------------
CREATE TABLE MU_DON_HANG (
    ma_dh       NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ma_kh       NUMBER        NOT NULL,
    ma_nv       NUMBER,       -- Cho phép NULL (khách tự đặt online chờ duyệt)
    ngay_dat    DATE          DEFAULT SYSDATE NOT NULL,
    tong_tien   NUMBER(12, 0) DEFAULT 0 NOT NULL,
    trang_thai  VARCHAR2(20)  DEFAULT 'CHO_XU_LY' NOT NULL,
    CONSTRAINT PK_MU_DON_HANG    PRIMARY KEY (ma_dh),
    CONSTRAINT FK_DH_KHACH_HANG  FOREIGN KEY (ma_kh) REFERENCES MU_KHACH_HANG(ma_kh) ON DELETE CASCADE,
    CONSTRAINT FK_DH_NHAN_VIEN   FOREIGN KEY (ma_nv) REFERENCES MU_NHAN_VIEN(ma_nv) ON DELETE SET NULL,
    CONSTRAINT CHK_TONG_TIEN_DH  CHECK (tong_tien >= 0),
    CONSTRAINT CHK_TRANG_THAI_DH CHECK (trang_thai IN ('CHO_XU_LY', 'DANG_GIAO', 'HOAN_THANH', 'DA_HUY'))
);

-- -------------------------------------------------------
-- 7. Bảng MU_CHI_TIET: Chi tiết mặt hàng trong đơn bán (Detail)
-- -------------------------------------------------------
CREATE TABLE MU_CHI_TIET (
    ma_ct       NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ma_dh       NUMBER        NOT NULL,
    ma_mu       NUMBER        NOT NULL,
    so_luong    NUMBER(4, 0)  NOT NULL,
    don_gia     NUMBER(10, 0) NOT NULL,
    CONSTRAINT PK_MU_CHI_TIET    PRIMARY KEY (ma_ct),
    CONSTRAINT FK_CT_DON_HANG    FOREIGN KEY (ma_dh) REFERENCES MU_DON_HANG(ma_dh) ON DELETE CASCADE,
    CONSTRAINT FK_CT_SAN_PHAM    FOREIGN KEY (ma_mu) REFERENCES MU_SAN_PHAM(ma_mu),
    CONSTRAINT CHK_SO_LUONG_CT   CHECK (so_luong > 0),
    CONSTRAINT CHK_DON_GIA_CT    CHECK (don_gia > 0)
);

-- -------------------------------------------------------
-- 8. Bảng MU_THANH_TOAN: Giao dịch thanh toán đơn hàng (Quan hệ 1 - 1)
-- -------------------------------------------------------
CREATE TABLE MU_THANH_TOAN (
    ma_tt           NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ma_dh           NUMBER        NOT NULL,
    phuong_thuc     VARCHAR2(50)  DEFAULT 'TIEN_MAT' NOT NULL,
    so_tien         NUMBER(12, 0) NOT NULL,
    ngay_thanh_toan DATE          DEFAULT SYSDATE NOT NULL,
    trang_thai_tt   VARCHAR2(20)  DEFAULT 'THANH_CONG' NOT NULL,
    CONSTRAINT PK_MU_THANH_TOAN     PRIMARY KEY (ma_tt),
    CONSTRAINT UQ_TT_DON_HANG       UNIQUE (ma_dh), -- Đảm bảo quan hệ 1 - 1
    CONSTRAINT FK_TT_DON_HANG       FOREIGN KEY (ma_dh) REFERENCES MU_DON_HANG(ma_dh) ON DELETE CASCADE,
    CONSTRAINT CHK_PHUONG_THUC_TT   CHECK (phuong_thuc IN ('TIEN_MAT', 'CHUYEN_KHOAN_VIETQR', 'VNPAY', 'THE_ATM')),
    CONSTRAINT CHK_TRANG_THAI_TT    CHECK (trang_thai_tt IN ('THANH_CONG', 'DANG_XU_LY', 'THAT_BAI'))
);

-- -------------------------------------------------------
-- 9. Bảng MU_NHA_CUNG_CAP: Các đối tác cung ứng hàng hóa
-- -------------------------------------------------------
CREATE TABLE MU_NHA_CUNG_CAP (
    ma_ncc        NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ten_ncc       VARCHAR2(150) NOT NULL,
    nguoi_lien_he VARCHAR2(100),
    so_dien_thoai VARCHAR2(15)  NOT NULL,
    dia_chi       VARCHAR2(200),
    email         VARCHAR2(100),
    CONSTRAINT PK_MU_NHA_CUNG_CAP PRIMARY KEY (ma_ncc),
    CONSTRAINT UQ_TEN_NCC         UNIQUE (ten_ncc)
);

-- -------------------------------------------------------
-- 10. Bảng MU_PHIEU_NHAP: Quản lý đợt nhập hàng về kho (Master)
-- -------------------------------------------------------
CREATE TABLE MU_PHIEU_NHAP (
    ma_pn          NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ma_ncc         NUMBER        NOT NULL,
    ma_nv          NUMBER        NOT NULL,
    ngay_nhap      DATE          DEFAULT SYSDATE NOT NULL,
    tong_tien_nhap NUMBER(14, 0) DEFAULT 0 NOT NULL,
    ghi_chu        VARCHAR2(255),
    CONSTRAINT PK_MU_PHIEU_NHAP   PRIMARY KEY (ma_pn),
    CONSTRAINT FK_PN_NCC          FOREIGN KEY (ma_ncc) REFERENCES MU_NHA_CUNG_CAP(ma_ncc),
    CONSTRAINT FK_PN_NHAN_VIEN    FOREIGN KEY (ma_nv)  REFERENCES MU_NHAN_VIEN(ma_nv),
    CONSTRAINT CHK_TONG_TIEN_PN   CHECK (tong_tien_nhap >= 0)
);

-- -------------------------------------------------------
-- 11. Bảng MU_CHI_TIET_PHIEU_NHAP: Chi tiết từng loại mũ nhập kho (Detail)
-- -------------------------------------------------------
CREATE TABLE MU_CHI_TIET_PHIEU_NHAP (
    ma_ctpn       NUMBER        GENERATED ALWAYS AS IDENTITY START WITH 1 INCREMENT BY 1,
    ma_pn         NUMBER        NOT NULL,
    ma_mu         NUMBER        NOT NULL,
    so_luong_nhap NUMBER(5, 0)  NOT NULL,
    gia_nhap      NUMBER(10, 0) NOT NULL,
    CONSTRAINT PK_MU_CT_PHIEU_NHAP PRIMARY KEY (ma_ctpn),
    CONSTRAINT FK_CTPN_PHIEU_NHAP  FOREIGN KEY (ma_pn) REFERENCES MU_PHIEU_NHAP(ma_pn) ON DELETE CASCADE,
    CONSTRAINT FK_CTPN_SAN_PHAM    FOREIGN KEY (ma_mu) REFERENCES MU_SAN_PHAM(ma_mu),
    CONSTRAINT CHK_SL_NHAP         CHECK (so_luong_nhap > 0),
    CONSTRAINT CHK_GIA_NHAP        CHECK (gia_nhap > 0)
);

COMMIT;


-- [PHAN 2] Nap du lieu mau cho 11 bang

-- 2.1. MU_DANH_MUC (5 danh muc)
INSERT INTO MU_DANH_MUC (ten_dm, quy_chuan, mo_ta) VALUES ('Mũ bảo hiểm Nửa Đầu (1/2)', 'QCVN 2:2008', 'Nhỏ gọn, thoáng mát đi phố hằng ngày');
INSERT INTO MU_DANH_MUC (ten_dm, quy_chuan, mo_ta) VALUES ('Mũ bảo hiểm 3/4 Đầu',       'QCVN 2:2008', 'Bảo vệ vùng gáy và tai, phong cách thời trang');
INSERT INTO MU_DANH_MUC (ten_dm, quy_chuan, mo_ta) VALUES ('Mũ bảo hiểm Fullface',      'ECE 22.05 / DOT', 'Trùm kín toàn bộ đầu và cằm, an toàn tối đa đi tour xa');
INSERT INTO MU_DANH_MUC (ten_dm, quy_chuan, mo_ta) VALUES ('Mũ bảo hiểm Lật Hàm (Modular)', 'DOT / QCVN', 'Linh hoạt biến đổi giữa 3/4 và Fullface');
INSERT INTO MU_DANH_MUC (ten_dm, quy_chuan, mo_ta) VALUES ('Mũ bảo hiểm Trẻ Em',        'QCVN 2:2008', 'Trọng lượng siêu nhẹ cho học sinh');
COMMIT;

-- 2.2. Nạp Bảng MU_THUONG_HIEU (5 thương hiệu hàng đầu)
INSERT INTO MU_THUONG_HIEU (ten_th, xuat_xu, email_hang) VALUES ('Royal Helmet', 'Việt Nam', 'contact@royalhelmet.vn');
INSERT INTO MU_THUONG_HIEU (ten_th, xuat_xu, email_hang) VALUES ('Andes Helmet', 'Đài Loan', 'support@andes.com.tw');
INSERT INTO MU_THUONG_HIEU (ten_th, xuat_xu, email_hang) VALUES ('Asia Helmet',  'Việt Nam', 'info@asiamt.com.vn');
INSERT INTO MU_THUONG_HIEU (ten_th, xuat_xu, email_hang) VALUES ('GRS Helmet',   'Đài Loan', 'sales@grshelmet.com');
INSERT INTO MU_THUONG_HIEU (ten_th, xuat_xu, email_hang) VALUES ('HJC Helmet',   'Hàn Quốc', 'service@hjchelmets.kr');
COMMIT;

-- 2.3. Nạp Bảng MU_SAN_PHAM (20 sản phẩm đa dạng kiểu dáng, thương hiệu)
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (1, 1, 'Mũ Nửa Đầu Royal M20C Kính Trà',    'Có kính',    280000, 150);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (1, 2, 'Mũ Nửa Đầu Andes 139 Thông Thoáng',   'Không kính', 250000, 120);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (1, 3, 'Mũ Nửa Đầu Asia 106 Dáng Thể Thao',   'Không kính', 220000, 200);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (1, 4, 'Mũ Nửa Đầu GRS 102 Kính Ngắn Chống Chói', 'Có kính', 310000, 140);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (2, 1, 'Mũ 3/4 Royal M139 Kính Âm Thời Trang', 'Kính âm',  380000, 180);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (2, 2, 'Mũ 3/4 Andes 3S-382 Kính Gương Sang Trọng', 'Có kính', 420000, 110);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (2, 3, 'Mũ 3/4 Asia M168 Viền Da Cổ Điển',   'Không kính', 330000, 160);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (2, 4, 'Mũ 3/4 GRS A318 Kính Dài Che Toàn Mặt', 'Có kính', 390000, 130);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (3, 1, 'Mũ Fullface Royal M136 Đen Nhám Siêu Ngầu', 'Có kính', 550000, 95);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (3, 2, 'Mũ Fullface Andes Blade Kính Trong Suốt', 'Có kính', 620000, 80);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (3, 5, 'Mũ Fullface HJC CS-15 Chuẩn Đua Xe',  'Kính đôi',  1450000, 45);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (3, 1, 'Mũ Fullface Royal M138 Pro 2 Kính Cao Cấp', 'Kính đôi', 680000, 90);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (4, 1, 'Mũ Lật Hàm Royal M08 Tiện Lợi Đi Xa', 'Kính đôi', 790000, 60);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (4, 5, 'Mũ Lật Cằm HJC C91 Đẳng Cấp Quốc Tế', 'Kính đôi', 2650000, 30);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (5, 3, 'Mũ Trẻ Em Asia Panda Có Kính Chắn Gió', 'Có kính', 190000, 210);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (5, 1, 'Mũ Trẻ Em Royal Baby Nhiều Màu Sắc', 'Không kính', 160000, 190);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (2, 1, 'Mũ Bảo Hiểm 19-5 Có Kính Tiêu Chuẩn', 'Có kính',    330000, 150);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (2, 3, 'Mũ Bảo Hiểm P7 Có Kính Chống Lóa',   'Có kính',    330000, 120);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (1, 1, 'Mũ Bảo Hiểm 19-5 Không Kính Giá Rẻ',  'Không kính', 300000, 200);
INSERT INTO MU_SAN_PHAM (ma_dm, ma_th, ten_mu, loai_kinh, gia_ban, so_luong_ton) VALUES (1, 3, 'Mũ Bảo Hiểm P7 Không Kính Gọn Nhẹ',   'Không kính', 300000, 180);
COMMIT;

-- 2.4. Nạp Bảng MU_KHACH_HANG (20 khách hàng 5 quận Hà Nội)
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Nguyen Van An',    '0901234501', 'Cau Giay, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Tran Thi Binh',    '0901234502', 'Dong Da, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Le Minh Cuong',    '0901234503', 'Nam Tu Liem, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Pham Duc Dung',    '0901234504', 'Thanh Xuan, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Hoang Thu Giang',  '0901234505', 'Hai Ba Trung, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Vu Tuan Huy',      '0901234506', 'Cau Giay, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Phan Thanh Khoa',  '0901234507', 'Dong Da, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Dang Ngoc Linh',   '0901234508', 'Nam Tu Liem, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Bui Quang Nam',    '0901234509', 'Thanh Xuan, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Do Huu Phong',     '0901234510', 'Hai Ba Trung, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Nguyen Thi Quan',  '0901234511', 'Cau Giay, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Tran Van Son',     '0901234512', 'Dong Da, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Le Duc Thao',      '0901234513', 'Nam Tu Liem, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Pham Minh Trang',  '0901234514', 'Thanh Xuan, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Hoang Van Viet',   '0901234515', 'Hai Ba Trung, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Vu Thi An',        '0901234516', 'Cau Giay, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Phan Quang Binh',  '0901234517', 'Dong Da, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Dang Thu Cuong',   '0901234518', 'Nam Tu Liem, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Bui Tuan Dung',    '0901234519', 'Thanh Xuan, Ha Noi');
INSERT INTO MU_KHACH_HANG (ten_kh, so_dien_thoai, dia_chi) VALUES ('Do Thanh Giang',   '0901234520', 'Hai Ba Trung, Ha Noi');
COMMIT;

-- 2.5. Nạp Bảng MU_NHAN_VIEN (5 nhân sự chủ chốt)
INSERT INTO MU_NHAN_VIEN (ten_nv, so_dien_thoai, chuc_vu, luong_co_ban, ngay_vao_lam) VALUES ('Nguyen Van Dung', '0988111222', 'Quản lý cửa hàng', 15000000, DATE '2025-01-15');
INSERT INTO MU_NHAN_VIEN (ten_nv, so_dien_thoai, chuc_vu, luong_co_ban, ngay_vao_lam) VALUES ('Tran Thi Mai',   '0988333444', 'Nhân viên bán hàng ca sáng', 8000000, DATE '2025-06-01');
INSERT INTO MU_NHAN_VIEN (ten_nv, so_dien_thoai, chuc_vu, luong_co_ban, ngay_vao_lam) VALUES ('Le Hoang Long',  '0988555666', 'Nhân viên bán hàng ca chiều', 8000000, DATE '2025-08-10');
INSERT INTO MU_NHAN_VIEN (ten_nv, so_dien_thoai, chuc_vu, luong_co_ban, ngay_vao_lam) VALUES ('Pham Ngoc Anh',  '0988777888', 'Thủ kho kiêm nhập hàng', 9500000, DATE '2025-03-20');
INSERT INTO MU_NHAN_VIEN (ten_nv, so_dien_thoai, chuc_vu, luong_co_ban, ngay_vao_lam) VALUES ('Hoang Tuan Kiet','0988999000', 'Nhân viên bán hàng thực tập', 5000000, DATE '2026-09-01');
COMMIT;

-- 2.6. Nạp Bảng MU_DON_HANG (20 đơn hàng thực tế)
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (1,  2,    DATE '2026-10-01', 560000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (2,  2,    DATE '2026-10-02', 760000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (3,  3,    DATE '2026-10-03', 420000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (4,  1,    DATE '2026-10-05', 1100000, 'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (5,  3,    DATE '2026-10-07', 380000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (6,  2,    DATE '2026-10-08', 990000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (7,  2,    DATE '2026-10-10', 330000,  'DANG_GIAO');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (8,  3,    DATE '2026-10-12', 620000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (9,  1,    DATE '2026-10-14', 1450000, 'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (10, 2,    DATE '2026-10-15', 680000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (11, 3,    DATE '2026-10-17', 790000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (12, 1,    DATE '2026-10-18', 300000,  'DA_HUY');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (13, 2,    DATE '2026-10-20', 2650000, 'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (14, 3,    DATE '2026-10-22', 380000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (15, 2,    DATE '2026-10-24', 320000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (16, NULL, DATE '2026-10-25', 330000,  'CHO_XU_LY'); -- Đơn online mới đặt
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (17, 3,    DATE '2026-10-27', 660000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (18, 1,    DATE '2026-10-28', 330000,  'HOAN_THANH');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (19, 2,    DATE '2026-10-30', 900000,  'DANG_GIAO');
INSERT INTO MU_DON_HANG (ma_kh, ma_nv, ngay_dat, tong_tien, trang_thai) VALUES (20, NULL, DATE '2026-11-01', 300000,  'CHO_XU_LY'); -- Đơn online mới đặt
COMMIT;

-- 2.7. Nạp Bảng MU_CHI_TIET (20 chi tiết đơn bán)
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (1,  1,  2, 280000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (2,  5,  2, 380000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (3,  6,  1, 420000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (4,  9,  2, 550000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (5,  5,  1, 380000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (6,  17, 3, 330000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (7,  18, 1, 330000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (8,  10, 1, 620000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (9,  11, 1, 1450000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (10, 12, 1, 680000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (11, 13, 1, 790000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (12, 19, 1, 300000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (13, 14, 1, 2650000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (14, 5,  1, 380000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (15, 16, 2, 160000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (16, 17, 1, 330000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (17, 18, 2, 330000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (18, 17, 1, 330000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (19, 20, 3, 300000);
INSERT INTO MU_CHI_TIET (ma_dh, ma_mu, so_luong, don_gia) VALUES (20, 19, 1, 300000);
COMMIT;

-- 2.8. Nạp Bảng MU_THANH_TOAN (20 giao dịch tương ứng 20 đơn hàng)
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (1,  'TIEN_MAT',             560000,  DATE '2026-10-01', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (2,  'CHUYEN_KHOAN_VIETQR',  760000,  DATE '2026-10-02', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (3,  'VNPAY',                420000,  DATE '2026-10-03', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (4,  'THE_ATM',              1100000, DATE '2026-10-05', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (5,  'TIEN_MAT',             380000,  DATE '2026-10-07', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (6,  'CHUYEN_KHOAN_VIETQR',  990000,  DATE '2026-10-08', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (7,  'TIEN_MAT',             330000,  DATE '2026-10-10', 'DANG_XU_LY');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (8,  'VNPAY',                620000,  DATE '2026-10-12', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (9,  'CHUYEN_KHOAN_VIETQR',  1450000, DATE '2026-10-14', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (10, 'TIEN_MAT',             680000,  DATE '2026-10-15', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (11, 'VNPAY',                790000,  DATE '2026-10-17', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (12, 'TIEN_MAT',             300000,  DATE '2026-10-18', 'THAT_BAI'); -- Đơn hủy
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (13, 'CHUYEN_KHOAN_VIETQR',  2650000, DATE '2026-10-20', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (14, 'THE_ATM',              380000,  DATE '2026-10-22', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (15, 'TIEN_MAT',             320000,  DATE '2026-10-24', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (16, 'VNPAY',                330000,  DATE '2026-10-25', 'DANG_XU_LY');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (17, 'CHUYEN_KHOAN_VIETQR',  660000,  DATE '2026-10-27', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (18, 'TIEN_MAT',             330000,  DATE '2026-10-28', 'THANH_CONG');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (19, 'TIEN_MAT',             900000,  DATE '2026-10-30', 'DANG_XU_LY');
INSERT INTO MU_THANH_TOAN (ma_dh, phuong_thuc, so_tien, ngay_thanh_toan, trang_thai_tt) VALUES (20, 'CHUYEN_KHOAN_VIETQR',  300000,  DATE '2026-11-01', 'DANG_XU_LY');
COMMIT;

-- 2.9. Nạp Bảng MU_NHA_CUNG_CAP (5 nhà sản xuất và phân phối lớn)
INSERT INTO MU_NHA_CUNG_CAP (ten_ncc, nguoi_lien_he, so_dien_thoai, dia_chi, email) 
VALUES ('Công ty TNHH MAFA VN (Nhà máy Royal)', 'Le Van Binh', '02838112233', 'KCN Hai Son, Long An', 'supply@mafa.com.vn');

INSERT INTO MU_NHA_CUNG_CAP (ten_ncc, nguoi_lien_he, so_dien_thoai, dia_chi, email) 
VALUES ('Công ty TNHH Mũ Bảo Hiểm Á Châu (Asia)', 'Nguyen Thi Nga', '02839998877', 'KCN Vinh Loc, Binh Chanh, TP.HCM', 'asia.orders@asiamt.com.vn');

INSERT INTO MU_NHA_CUNG_CAP (ten_ncc, nguoi_lien_he, so_dien_thoai, dia_chi, email) 
VALUES ('Công ty TNHH Long Huei (Andes va GRS)', 'Hoang Minh Chien', '02743789123', 'KCN Song Than 2, Binh Duong', 'sales@longhuei.com.vn');

INSERT INTO MU_NHA_CUNG_CAP (ten_ncc, nguoi_lien_he, so_dien_thoai, dia_chi, email) 
VALUES ('Công ty TNHH HJC Vina (Xuất khẩu Quốc tế)', 'Kim Dong Suk', '02223848586', 'KCN Que Vo, Bac Ninh', 'sales_vn@hjchelmets.com');

INSERT INTO MU_NHA_CUNG_CAP (ten_ncc, nguoi_lien_he, so_dien_thoai, dia_chi, email) 
VALUES ('Công ty Cổ phần Phụ tùng xe máy Hà Nội', 'Pham Quoc Dat', '02437665544', 'KCN Quang Minh, Me Linh, Ha Noi', 'phutung.hn@hanoibike.vn');
COMMIT;

-- 2.10. Nạp Bảng MU_PHIEU_NHAP (5 đợt nhập hàng lớn bổ sung kho)
INSERT INTO MU_PHIEU_NHAP (ma_ncc, ma_nv, ngay_nhap, tong_tien_nhap, ghi_chu) VALUES (1, 4, DATE '2026-09-10', 45000000, 'Nhập lô mũ Royal đầu mùa thu');
INSERT INTO MU_PHIEU_NHAP (ma_ncc, ma_nv, ngay_nhap, tong_tien_nhap, ghi_chu) VALUES (2, 4, DATE '2026-09-15', 38000000, 'Nhập bổ sung mũ Asia trẻ em và 3/4');
INSERT INTO MU_PHIEU_NHAP (ma_ncc, ma_nv, ngay_nhap, tong_tien_nhap, ghi_chu) VALUES (3, 4, DATE '2026-09-20', 52000000, 'Nhập mũ Andes và GRS cao cấp');
INSERT INTO MU_PHIEU_NHAP (ma_ncc, ma_nv, ngay_nhap, tong_tien_nhap, ghi_chu) VALUES (4, 4, DATE '2026-09-25', 68000000, 'Nhập mũ Fullface HJC phân khối lớn');
INSERT INTO MU_PHIEU_NHAP (ma_ncc, ma_nv, ngay_nhap, tong_tien_nhap, ghi_chu) VALUES (1, 4, DATE '2026-10-05', 41000000, 'Nhập bổ sung đợt 2 mũ Royal M139');
COMMIT;

-- 2.11. Nạp Bảng MU_CHI_TIET_PHIEU_NHAP (10 dòng chi tiết nhập - ghi nhận giá vốn gốc)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (1, 1,  100, 180000); -- Royal M20C (nhập 180k, bán 280k)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (1, 5,  100, 270000); -- Royal M139 (nhập 270k, bán 380k)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (2, 3,  120, 140000); -- Asia 106   (nhập 140k, bán 220k)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (2, 15, 100, 120000); -- Asia Panda (nhập 120k, bán 190k)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (3, 2,  80,  160000); -- Andes 139  (nhập 160k, bán 250k)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (3, 6,  70,  280000); -- Andes 3S   (nhập 280k, bán 420k)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (3, 4,  80,  200000); -- GRS 102    (nhập 200k, bán 310k)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (4, 11, 30,  950000); -- HJC CS-15  (nhập 950k, bán 1.450k)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (4, 14, 20, 1800000); -- HJC C91    (nhập 1.8tr, bán 2.65tr)
INSERT INTO MU_CHI_TIET_PHIEU_NHAP (ma_pn, ma_mu, so_luong_nhap, gia_nhap) VALUES (5, 9,  60,  370000); -- Royal M136 (nhập 370k, bán 550k)
COMMIT;


-- [PHAN 3] Tao Index va View ho tro truy van, bao cao

CREATE INDEX IDX_SP_DANH_MUC    ON MU_SAN_PHAM(ma_dm);
CREATE INDEX IDX_SP_THUONG_HIEU ON MU_SAN_PHAM(ma_th);
CREATE INDEX IDX_DH_KHACH_HANG  ON MU_DON_HANG(ma_kh);
CREATE INDEX IDX_DH_NHAN_VIEN   ON MU_DON_HANG(ma_nv);
CREATE INDEX IDX_CT_DON_HANG    ON MU_CHI_TIET(ma_dh);
CREATE INDEX IDX_CT_SAN_PHAM    ON MU_CHI_TIET(ma_mu);
CREATE INDEX IDX_PN_NCC         ON MU_PHIEU_NHAP(ma_ncc);
CREATE INDEX IDX_PN_NHAN_VIEN   ON MU_PHIEU_NHAP(ma_nv);

-- View 1: Hóa đơn bán hàng tổng hợp đa bảng
CREATE OR REPLACE VIEW V_HOA_DON AS
SELECT dh.ma_dh,
       kh.ten_kh,
       kh.so_dien_thoai AS sdt_khach,
       NVL(nv.ten_nv, 'Đơn online tự đặt') AS nguoi_duyet_don,
       dh.ngay_dat,
       sp.ten_mu,
       dm.ten_dm,
       th.ten_th,
       ct.so_luong,
       ct.don_gia,
       (ct.so_luong * ct.don_gia) AS thanh_tien,
       tt.phuong_thuc,
       tt.trang_thai_tt
FROM MU_DON_HANG dh
JOIN MU_KHACH_HANG kh ON dh.ma_kh = kh.ma_kh
LEFT JOIN MU_NHAN_VIEN nv ON dh.ma_nv = nv.ma_nv
JOIN MU_CHI_TIET ct ON dh.ma_dh = ct.ma_dh
JOIN MU_SAN_PHAM sp ON ct.ma_mu = sp.ma_mu
JOIN MU_DANH_MUC dm ON sp.ma_dm = dm.ma_dm
JOIN MU_THUONG_HIEU th ON sp.ma_th = th.ma_th
LEFT JOIN MU_THANH_TOAN tt ON dh.ma_dh = tt.ma_dh;

-- View 2: Thống kê Doanh thu, Tiền vốn và Lợi nhuận gộp theo từng dòng mũ
CREATE OR REPLACE VIEW V_BAO_CAO_DOANH_THU_LOI_NHUAN AS
SELECT sp.ma_mu,
       sp.ten_mu,
       th.ten_th,
       dm.ten_dm,
       NVL(SUM(ct.so_luong), 0) AS da_ban,
       NVL(SUM(ct.so_luong * ct.don_gia), 0) AS tong_doanh_thu,
       NVL(SUM(ct.so_luong * ctpn.gia_nhap), 0) AS tong_gia_von,
       NVL(SUM(ct.so_luong * (ct.don_gia - ctpn.gia_nhap)), 0) AS loi_nhuan_gop
FROM MU_SAN_PHAM sp
JOIN MU_THUONG_HIEU th ON sp.ma_th = th.ma_th
JOIN MU_DANH_MUC dm ON sp.ma_dm = dm.ma_dm
LEFT JOIN MU_CHI_TIET ct ON sp.ma_mu = ct.ma_mu
LEFT JOIN (
    SELECT ma_mu, AVG(gia_nhap) AS gia_nhap
    FROM MU_CHI_TIET_PHIEU_NHAP
    GROUP BY ma_mu
) ctpn ON sp.ma_mu = ctpn.ma_mu
GROUP BY sp.ma_mu, sp.ten_mu, th.ten_th, dm.ten_dm;


-- [PHAN 4] Kiem tra so luong ban ghi tren 11 bang

SELECT '1. MU_DANH_MUC'              AS ten_bang, COUNT(*) AS so_ban_ghi FROM MU_DANH_MUC              UNION ALL
SELECT '2. MU_THUONG_HIEU',                       COUNT(*)               FROM MU_THUONG_HIEU           UNION ALL
SELECT '3. MU_SAN_PHAM',                          COUNT(*)               FROM MU_SAN_PHAM              UNION ALL
SELECT '4. MU_KHACH_HANG',                        COUNT(*)               FROM MU_KHACH_HANG            UNION ALL
SELECT '5. MU_NHAN_VIEN',                         COUNT(*)               FROM MU_NHAN_VIEN             UNION ALL
SELECT '6. MU_DON_HANG',                          COUNT(*)               FROM MU_DON_HANG              UNION ALL
SELECT '7. MU_CHI_TIET',                          COUNT(*)               FROM MU_CHI_TIET              UNION ALL
SELECT '8. MU_THANH_TOAN',                        COUNT(*)               FROM MU_THANH_TOAN            UNION ALL
SELECT '9. MU_NHA_CUNG_CAP',                      COUNT(*)               FROM MU_NHA_CUNG_CAP          UNION ALL
SELECT '10. MU_PHIEU_NHAP',                       COUNT(*)               FROM MU_PHIEU_NHAP            UNION ALL
SELECT '11. MU_CHI_TIET_PHIEU_NHAP',              COUNT(*)               FROM MU_CHI_TIET_PHIEU_NHAP;
