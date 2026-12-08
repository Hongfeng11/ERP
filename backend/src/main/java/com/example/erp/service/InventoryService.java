package com.example.erp.service;

import com.example.erp.common.BusinessException;
import com.example.erp.dto.InvoiceRequest;
import com.example.erp.dto.OutboundRequest;
import com.example.erp.entity.*;
import com.example.erp.mapper.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service public class InventoryService {
 private final ContractMapper contracts;private final InvoiceMapper invoices;private final StockMapper stock;private final CurrentActor actor;private final AuditService audit;
 public InventoryService(ContractMapper c,InvoiceMapper i,StockMapper s,CurrentActor a,AuditService l){contracts=c;invoices=i;stock=s;actor=a;audit=l;}
 @Transactional public InvoiceRecord invoice(long contractId,InvoiceRequest req){var who=actor.employee();ErpContract c=contracts.selectById(contractId);if(c==null)throw BusinessException.conflict("合同不存在");if(contracts.addInvoiceIfWithinLimit(contractId,req.amount())==0)throw BusinessException.exceeded("累计开票金额不能超过合同总额");InvoiceRecord invoice=new InvoiceRecord();invoice.contractId=contractId;invoice.amount=req.amount();invoice.createdBy=who.id;invoices.insert(invoice);audit.record(who.id,"CREATE_INVOICE","CONTRACT",contractId,"开票金额 "+req.amount());return invoice;}
 @Transactional public StockItem outbound(long stockId,OutboundRequest req){var who=actor.employee();if(stock.deduct(stockId,req.quantity())==0)throw BusinessException.exceeded("出库数量不能超过当前可用库存");StockItem item=stock.selectById(stockId);audit.record(who.id,"STOCK_OUTBOUND","STOCK",stockId,"出库数量 "+req.quantity());return item;}
}
