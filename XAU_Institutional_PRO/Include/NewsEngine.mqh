#ifndef XIP_NEWS_ENGINE_MQH
#define XIP_NEWS_ENGINE_MQH

#include "Types.mqh"

class CXIPNewsEngine
{
private:
   bool     m_enabled;
   datetime m_block_from;
   datetime m_block_to;

   void ResetResult(XIPNewsResult &result)
   {
      result.ready   = false;
      result.blocked = false;
      result.message = "Aguardando dados";
   }

public:
   CXIPNewsEngine()
   {
      m_enabled = false;
      m_block_from = 0;
      m_block_to = 0;
   }

   bool Init(const bool enabled,
             const datetime block_from,
             const datetime block_to)
   {
      m_enabled = enabled;
      m_block_from = block_from;
      m_block_to = block_to;

      Print("NewsEngine | Inicializado.");
      return true;
   }

   void Deinit()
   {
   }

   bool Update(const XIPMarketSnapshot &snapshot,
               XIPNewsResult &result)
   {
      ResetResult(result);

      result.ready = true;

      if(!m_enabled)
      {
         result.message = "Filtro noticias off";
         return true;
      }

      if(m_block_from > 0 && m_block_to > m_block_from &&
         snapshot.server_time >= m_block_from &&
         snapshot.server_time <= m_block_to)
      {
         result.blocked = true;
         result.message = "Janela de noticia";
         return true;
      }

      result.message = "Sem bloqueio noticia";
      return true;
   }
};

#endif
