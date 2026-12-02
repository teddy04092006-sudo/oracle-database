-- BTL CÔNG NGHỆ ORACLE - NHÓM 6 - CNTTVA1 K65
-- FILE 03: QUẢN TRỊ CSDL ORACLE (DBA)
-- Nội dung: Instance, Tablespace/Datafile, Phục hồi Datafile, User/Role, Data Pump
ALTER SESSION SET CURRENT_SCHEMA = ql_mubaohiem;
-- 0 Dọn dẹp môi trường trước khi demo lại từ đầu 
-- Chuyển đúng vào Pluggable Database của bài làm
ALTER SESSION SET CONTAINER = freepdb1;
ALTER SESSION SET CONTAINER = CDB$ROOT;
-- 1. Mở lại truy cập bình thường (nếu đang bật Restricted Session)
ALTER SYSTEM DISABLE RESTRICTED SESSION;

-- 2. Xóa 11 bảng nhân bản & user dự phòng tạo ra từ lệnh impdp (Mục 5)
DROP USER ql_mubaohiem_bk CASCADE;

-- 3. Xóa 2 user nhân viên và 2 role phân quyền (Mục 4)
DROP USER nv_banhang01 CASCADE;
DROP USER ql_kho01 CASCADE;
DROP ROLE ROLE_NV_BANHANG;
DROP ROLE ROLE_QUANLY_KHO;

-- 4. Xóa Directory Data Pump (Mục 5)
DROP DIRECTORY DP_MUBAOHIEM_DIR;

-- 5. Xóa Tablespace mở rộng & Tablespace nháp (tự động xóa sạch cả file mr01, mr02, mr02_moved trên ổ đĩa)
DROP TABLESPACE TBS_MUBAOHIEM_MO_RONG INCLUDING CONTENTS AND DATAFILES;
DROP TABLESPACE TBS_NHAP INCLUDING CONTENTS AND DATAFILES;

-- 6. Đưa kích thước file dữ liệu chính về lại 50M ban đầu (Mục 2.4)
ALTER DATABASE DATAFILE 'tbs_mubaohiem01.dbf' RESIZE 50M;
-- 1. Thoát ra ngoài Root Container
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- 2. Đổi mật khẩu cho user system áp dụng toàn hệ thống
ALTER USER system IDENTIFIED BY "Oracle2026" CONTAINER=ALL;

-- 3. Quay lại Pluggable Database freepdb1 để làm các phần DBA tiếp theo
ALTER SESSION SET CONTAINER = freepdb1;
-- Nếu cần xóa file backup cũ ở CMD Windows: del /Q C:\oracle_backup\*.* && rmdir C:\oracle_backup


-- 1 QUẢN LÝ INSTANCE (Chạy trong SQL*Plus: sqlplus / as sysdba)

-- 1.1. Tắt cơ sở dữ liệu hoàn toàn ở chế độ an toàn IMMEDIATE
SHUTDOWN IMMEDIATE;

-- 1.2. Khởi động Instance tuần tự qua các tầng kiến trúc
STARTUP NOMOUNT;        -- Giai đoạn 1: Khởi tạo vùng nhớ SGA, tiến trình nền Background Processes, đọc SPFILE
ALTER DATABASE MOUNT;   -- Giai đoạn 2: Định vị và mở Control Files, kiểm tra tính toàn vẹn Datafiles
ALTER DATABASE OPEN;    -- Giai đoạn 3: Mở toàn bộ Datafiles và Online Redo Logs, CSDL sẵn sàng phục vụ

-- 1.3. Kiểm tra trạng thái Pluggable Database (PDB)
SHOW PDBS;

-- 1.4. Minh họa mở PDB freepdb1 ở chế độ CHỈ ĐỌC (READ ONLY)
ALTER PLUGGABLE DATABASE freepdb1 CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE freepdb1 OPEN READ ONLY;
SHOW PDBS;  -- Xác nhận OPEN MODE = READ ONLY

-- 1.5. Chuyển lại chế độ ĐỌC GHI bình thường (READ WRITE)
ALTER PLUGGABLE DATABASE freepdb1 CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE freepdb1 OPEN READ WRITE;
SHOW PDBS;  -- Xác nhận OPEN MODE = READ WRITE

-- 1.6. Bật/Tắt chế độ giới hạn phiên kết nối (RESTRICTED SESSION)
ALTER SESSION SET CONTAINER = freepdb1;
ALTER SYSTEM ENABLE RESTRICTED SESSION;  -- Chỉ user có quyền RESTRICTED SESSION (DBA) mới kết nối được
ALTER SYSTEM DISABLE RESTRICTED SESSION; -- Mở lại truy cập bình thường cho người dùng


-- 2 QUẢN TRỊ TABLESPACE VÀ DATAFILE

ALTER SESSION SET CONTAINER = freepdb1;

-- 2.1. Xem thông tin Tablespace chính của đề tài
COLUMN file_name FORMAT A60;
SELECT tablespace_name,
       file_id,
       file_name,
       ROUND(bytes / (1024 * 1024), 2) AS size_mb,
       autoextensible,
       status
FROM dba_data_files
WHERE tablespace_name = 'TBS_MUBAOHIEM';

-- 2.2. Tạo thêm một Tablespace mở rộng (SMALLFILE) chứa các Datafile bổ sung
CREATE SMALLFILE TABLESPACE TBS_MUBAOHIEM_MO_RONG
    DATAFILE 'tbs_mubaohiem_mr01.dbf' SIZE 20M AUTOEXTEND ON NEXT 5M MAXSIZE 100M;

-- 2.3. Thêm một Datafile thứ 2 vào Tablespace mở rộng
ALTER TABLESPACE TBS_MUBAOHIEM_MO_RONG
    ADD DATAFILE 'tbs_mubaohiem_mr02.dbf' SIZE 20M AUTOEXTEND ON NEXT 5M MAXSIZE 200M;

-- 2.4. Thay đổi kích thước (Resize) Datafile chính và phụ
ALTER DATABASE DATAFILE 'tbs_mubaohiem01.dbf'    RESIZE 60M;
ALTER DATABASE DATAFILE 'tbs_mubaohiem_mr02.dbf' RESIZE 30M;

-- 2.5. Bật/Tắt chế độ tự động mở rộng (Autoextend) của Datafile
ALTER DATABASE DATAFILE 'tbs_mubaohiem_mr02.dbf' AUTOEXTEND OFF;
ALTER DATABASE DATAFILE 'tbs_mubaohiem_mr02.dbf' AUTOEXTEND ON NEXT 10M MAXSIZE 300M;

-- 2.6. Truy vấn giám sát dung lượng toàn bộ Datafile của đề tài
SELECT tablespace_name,
       file_id,
       file_name,
       ROUND(bytes / (1024 * 1024), 2) AS size_mb,
       autoextensible,
       status
FROM dba_data_files
WHERE tablespace_name LIKE 'TBS_MUBAOHIEM%'
ORDER BY tablespace_name, file_id;

-- 2.7. Minh họa tạo Tablespace nháp, chuyển READ ONLY, rồi XÓA hoàn toàn
CREATE SMALLFILE TABLESPACE TBS_NHAP DATAFILE 'tbs_nhap01.dbf' SIZE 10M;
ALTER TABLESPACE TBS_NHAP READ ONLY;
ALTER TABLESPACE TBS_NHAP READ WRITE;
DROP TABLESPACE TBS_NHAP INCLUDING CONTENTS AND DATAFILES;

-- 3 DI CHUYỂN DATAFILE VÀ KHÔI PHỤC KHI GẶP SỰ CỐ

-- 3.1. Kiểm tra file_id và tên đầy đủ của datafile hiện có
SELECT file_id, file_name, status, online_status
FROM dba_data_files
WHERE tablespace_name = 'TBS_MUBAOHIEM_MO_RONG';

-- 3.2. Giả lập sự cố và phục hồi Datafile (Media Recovery)
ALTER DATABASE DATAFILE 'tbs_mubaohiem_mr02.dbf' OFFLINE;   -- Đưa datafile về Offline
RECOVER DATAFILE 'tbs_mubaohiem_mr02.dbf';                  -- Khôi phục từ Redo Log
ALTER DATABASE DATAFILE 'tbs_mubaohiem_mr02.dbf' ONLINE;    -- Đưa Online trở lại

-- 3.3. Kiểm tra lại trạng thái ONLINE_STATUS
SELECT file_id, file_name, status, online_status
FROM dba_data_files
WHERE tablespace_name = 'TBS_MUBAOHIEM_MO_RONG';

-- 3.4. Di chuyển / Đổi tên Datafile (Offline Move - dùng cho Oracle Free)
-- Bước 1: Đưa Tablespace về Offline
ALTER TABLESPACE TBS_MUBAOHIEM_MO_RONG OFFLINE NORMAL;
-- Bước 2: Copy/đổi tên file trên hệ điều hành sang đường dẫn mới
-- (Ví dụ copy file tbs_mubaohiem_mr02.dbf thành tbs_mubaohiem_mr02_moved.dbf)
-- Bước 3: Cập nhật đường dẫn mới trong Control File (thay đúng đường dẫn đầy đủ trên máy)
-- ALTER DATABASE RENAME FILE '.../tbs_mubaohiem_mr02.dbf' TO '.../tbs_mubaohiem_mr02_moved.dbf';
-- Bước 4: Đưa Tablespace hoạt động Online trở lại
ALTER TABLESPACE TBS_MUBAOHIEM_MO_RONG ONLINE;


-- 4 QUẢN TRỊ NGƯỜI DÙNG, PHÂN QUYỀN VÀ ROLE TRÊN 11 BẢNG

ALTER SESSION SET CONTAINER = freepdb1;

-- 4.1. Tạo các Chức danh nghiệp vụ (Role)
CREATE ROLE ROLE_NV_BANHANG;    -- Nhân viên bán hàng & chốt đơn
CREATE ROLE ROLE_QUANLY_KHO;    -- Quản lý kho hàng & nhập xuất

-- 4.2. Phân quyền chi tiết cho Role NHÂN VIÊN BÁN HÀNG
-- Được xem danh mục, hãng, sản phẩm; tạo khách hàng, đơn hàng, chi tiết đơn và thanh toán
GRANT SELECT ON ql_mubaohiem.MU_DANH_MUC    TO ROLE_NV_BANHANG;
GRANT SELECT ON ql_mubaohiem.MU_THUONG_HIEU TO ROLE_NV_BANHANG;
GRANT SELECT ON ql_mubaohiem.MU_SAN_PHAM    TO ROLE_NV_BANHANG;
GRANT SELECT ON ql_mubaohiem.MU_NHAN_VIEN   TO ROLE_NV_BANHANG;
GRANT SELECT, INSERT, UPDATE ON ql_mubaohiem.MU_KHACH_HANG TO ROLE_NV_BANHANG;
GRANT SELECT, INSERT, UPDATE ON ql_mubaohiem.MU_DON_HANG   TO ROLE_NV_BANHANG;
GRANT SELECT, INSERT         ON ql_mubaohiem.MU_CHI_TIET   TO ROLE_NV_BANHANG;
GRANT SELECT, INSERT, UPDATE ON ql_mubaohiem.MU_THANH_TOAN TO ROLE_NV_BANHANG;

-- 4.3. Phân quyền chi tiết cho Role QUẢN LÝ KHO
-- Toàn quyền trên sản phẩm, danh mục, hãng, nhà cung cấp và phiếu nhập
GRANT SELECT, INSERT, UPDATE, DELETE ON ql_mubaohiem.MU_DANH_MUC            TO ROLE_QUANLY_KHO;
GRANT SELECT, INSERT, UPDATE, DELETE ON ql_mubaohiem.MU_THUONG_HIEU         TO ROLE_QUANLY_KHO;
GRANT SELECT, INSERT, UPDATE, DELETE ON ql_mubaohiem.MU_SAN_PHAM            TO ROLE_QUANLY_KHO;
GRANT SELECT, INSERT, UPDATE, DELETE ON ql_mubaohiem.MU_NHA_CUNG_CAP        TO ROLE_QUANLY_KHO;
GRANT SELECT, INSERT, UPDATE         ON ql_mubaohiem.MU_PHIEU_NHAP          TO ROLE_QUANLY_KHO;
GRANT SELECT, INSERT, UPDATE         ON ql_mubaohiem.MU_CHI_TIET_PHIEU_NHAP TO ROLE_QUANLY_KHO;
GRANT SELECT                         ON ql_mubaohiem.MU_DON_HANG            TO ROLE_QUANLY_KHO;
GRANT SELECT                         ON ql_mubaohiem.MU_CHI_TIET            TO ROLE_QUANLY_KHO;

-- 4.4. Tạo User người dùng thực tế và gán Role
CREATE USER nv_banhang01 IDENTIFIED BY "BanHang2026"
    DEFAULT TABLESPACE TBS_MUBAOHIEM QUOTA 20M ON TBS_MUBAOHIEM;

CREATE USER ql_kho01 IDENTIFIED BY "QuanLyKho2026"
    DEFAULT TABLESPACE TBS_MUBAOHIEM QUOTA 20M ON TBS_MUBAOHIEM;

GRANT CREATE SESSION TO nv_banhang01, ql_kho01;
GRANT ROLE_NV_BANHANG TO nv_banhang01;
GRANT ROLE_QUANLY_KHO TO ql_kho01;

-- 4.5. Kiểm tra danh sách quyền và Role đã cấp
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee IN ('NV_BANHANG01', 'QL_KHO01');
SELECT grantee, table_name, privilege FROM dba_tab_privs WHERE grantee IN ('ROLE_NV_BANHANG', 'ROLE_QUANLY_KHO');

-- 4.6. Minh họa Thu hồi quyền (Revoke) và Khóa/Mở khóa tài khoản
REVOKE DELETE ON ql_mubaohiem.MU_SAN_PHAM FROM ROLE_QUANLY_KHO;
ALTER USER nv_banhang01 ACCOUNT LOCK;
ALTER USER nv_banhang01 ACCOUNT UNLOCK;


-- 5 SAO LƯU VÀ PHỤC HỒI SCHEMA BẰNG ORACLE DATA PUMP

ALTER SESSION SET CONTAINER = freepdb1;
CREATE OR REPLACE DIRECTORY DP_MUBAOHIEM_DIR AS 'C:\oracle_backup';
GRANT READ, WRITE ON DIRECTORY DP_MUBAOHIEM_DIR TO system, ql_mubaohiem;

-- Lệnh thực thi ngoài Command Prompt (CMD):
-- 1. Tạo thư mục vật lý:
-- mkdir C:\oracle_backup
--
-- 2. Export Schema ql_mubaohiem (chứa đầy đủ 11 bảng):
-- expdp system/Oracle2026@localhost:1521/freepdb1 schemas=ql_mubaohiem directory=DP_MUBAOHIEM_DIR dumpfile=schema_mubaohiem_11bang.dmp logfile=export_mubaohiem.log
--
-- 3. Import nhân bản sang Schema dự phòng:
-- impdp system/Oracle2026@localhost:1521/freepdb1 directory=DP_MUBAOHIEM_DIR dumpfile=schema_mubaohiem_11bang.dmp logfile=import_mubaohiem.log remap_schema=ql_mubaohiem:ql_mubaohiem_bk
