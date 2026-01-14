use bai_01;

-- Thêm dữ liệu mẫu bổ sung nếu cần.
insert into likes (user_id, post_id, liked_at) values
(2, 3, '2025-01-13 09:00:00'),
(1, 4, '2025-01-13 10:00:00');

-- BEFORE INSERT: Kiểm tra không cho phép user like bài đăng của chính mình (nếu user_id = user_id của post thì RAISE ERROR).
delimiter $$
create trigger tg_insert_before
before insert on likes
for each row 
begin 
	declare post_own int;
	select user_id into post_own from posts where post_id = new.post_id;
    if new.user_id = post_own then 
		signal sqlstate  '45000'
        set message_text = 'RAISE ERROR';
	end if;
end $$
delimiter ;

-- AFTER INSERT/DELETE/UPDATE: Cập nhật like_count trong posts tương ứng (tăng/giảm khi thêm/xóa, điều chỉnh khi UPDATE post_id)
delimiter $$
 create trigger after_likes_insert 
 after insert on likes
 for each row
 begin 
	update posts
    set like_count = like_count + 1
    where post_id = new.post_id;
end $$
delimiter ;

delimiter $$
create trigger after_likes_delete
after delete on likes
for each row
begin
	update posts
    set like_count = like_count - 1
    where post_id = old.post_id;
end $$
delimiter ;

delimiter $$
create trigger after_update_like
after update on likes
for each row
begin 
	update posts
    set like_count = like_count + 1
    where post_id = new.post_id;
    
    update posts
    set like_count = like_count - 1
    where post_id = old.post_id;
end $$
delimiter ;

-- Thử like bài của chính mình (phải báo lỗi).
insert into likes (user_id, post_id, liked_at) values (1, 1, NOW());

-- Thêm like hợp lệ, kiểm tra like_count.
insert into likes (user_id, post_id, liked_at) values (2, 4, NOW());
select * from posts where post_id = 4;

-- UPDATE một like sang post khác, kiểm tra like_count của cả hai post.
update likes set post_id = 1 where like_count = 5;
select * from posts where post_id in (1,3);
-- Xóa like và kiểm tra.
delete from likes where like_count = 5;
select * from posts where post_id = 1;

-- Truy vấn SELECT từ posts và user_statistics (từ bài 2) để kiểm chứng.
select * from posts;
select * from user_statistics;
