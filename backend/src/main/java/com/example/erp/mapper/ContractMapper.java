package com.example.erp.mapper;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.erp.entity.ErpContract;
import org.apache.ibatis.annotations.Update;
import org.apache.ibatis.annotations.Param;
import java.math.BigDecimal;
public interface ContractMapper extends BaseMapper<ErpContract> {
 @Update("UPDATE contracts SET invoiced_amount = invoiced_amount + #{amount} WHERE id = #{id} AND invoiced_amount + #{amount} <= contracts.amount") int addInvoiceIfWithinLimit(@Param("id") Long id,@Param("amount") BigDecimal amount);
 @Update("UPDATE contracts SET status = #{next}, approved_by = #{approver} WHERE id = #{id} AND status = #{expected}") int transitionStatus(@Param("id") Long id,@Param("expected") String expected,@Param("next") String next,@Param("approver") Long approver);
}
