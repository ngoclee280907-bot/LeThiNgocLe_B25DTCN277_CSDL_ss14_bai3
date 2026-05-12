drop procedure if exists IssueMedicine;

delimiter //

create procedure IssueMedicine(
    in p_patient_id int,
    in p_medicine_id int,
    in p_quantity int,
    out p_message varchar(100)
)
begin

    declare v_stock int;
    declare v_price decimal(18,2);

    start transaction;

    select stock, price
    into v_stock, v_price
    from Medicines
    where medicine_id = p_medicine_id;

    if v_stock < p_quantity then

        rollback;

        set p_message = 'Lỗi: Số lượng tồn kho không đủ';

    else

        update Medicines
        set stock = stock - p_quantity
        where medicine_id = p_medicine_id;

        update Patient_Invoices
        set total_due = total_due + (p_quantity * v_price)
        where patient_id = p_patient_id;

        commit;

        set p_message = 'Đã cấp phát thành công';

    end if;
end //
delimiter ;