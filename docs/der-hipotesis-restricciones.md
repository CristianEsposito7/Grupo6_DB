# DER, hipótesis y restricciones del sistema hospitalario

Este documento consolida el **Diagrama Entidad-Relación (DER)** del sistema de
internaciones junto con las hipótesis académicas y las restricciones del modelo.
El DER se basa en el modelo relacional de referencia documentado en
[`app/CODEX_IMPLEMENTACION_SISTEMA_INTERNACIONES_v2.md`](../app/CODEX_IMPLEMENTACION_SISTEMA_INTERNACIONES_v2.md).
La correspondencia con el esquema SQL vigente y sus diferencias se encuentran en
[`docs/revision-esquema-hospital.md`](./revision-esquema-hospital.md).

> **Importante:** una hipótesis o regla del modelo conceptual no necesariamente
> está implementada mediante una FK, un `CHECK`, un `UNIQUE` o un procedimiento
> en el DDL actual. Las diferencias se indican explícitamente para evitar
> confundir el modelo esperado con las garantías reales de la base.

## 1. Diagrama Entidad-Relación

El siguiente diagrama utiliza notación Mermaid. Las entidades `ASIGNADO_A`,
`SE_ESPECIALIZA`, `PERIODO_DE_VACACIONES`, `HACE_GUARDIA_EN`,
`ES_PUNTO_DE_CONTROL_DE` y `REGISTRA` representan relaciones con atributos
propios o claves compuestas.

```drawio
<mxfile>
  <diagram id="808qxHhzEc96Hm9ou-l5" name="Página-1">
    <mxGraphModel dx="2" dy="1" grid="0" gridSize="10" guides="1" tooltips="0" connect="0" arrows="0" fold="0" page="0" pageScale="1" pageWidth="827" pageHeight="1169" math="0" shadow="0">
      <root>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-0" />
        <mxCell id="-1AeCxJBC5mr_1FuB3he-1" parent="-1AeCxJBC5mr_1FuB3he-0" />
        <UserObject label="" mermaidData="{&#xa;  &quot;data&quot;: &quot;erDiagram\n    PERSONA {\n        varchar tipo_doc PK\n        int nro_doc PK\n        varchar apellido\n        varchar nombre_persona\n        boolean es_paciente\n    }\n    PACIENTE {\n        varchar tipo_doc PK, FK\n        int nro_doc PK, FK\n        date fecha_nacimiento\n        char sexo\n    }\n    MEDICO {\n        int matricula PK\n        varchar cuil_cuit\n        image foto\n        int max_guardias\n        date fecha_ingreso\n        varchar tipo_doc FK\n        int nro_doc FK\n    }\n    INTERNACION {\n        int id_int PK\n        date fecha_inicio_int\n        date fecha_fin_int\n        varchar tipo_doc FK\n        int nro_doc FK\n        int matricula FK\n    }\n    ASIGNADO_A {\n        int id_int PK, FK\n        int nro_habitacion PK, FK\n        tinyint nro_cama PK, FK\n        date fecha_asignacion PK\n        time hora_asignacion PK\n    }\n    SECTOR {\n        int id_sector PK\n        varchar nombre_sector\n    }\n    HABITACION {\n        int nro_habitacion PK\n        int piso\n        char orientacion\n        int id_sector FK\n    }\n    CAMA {\n        int nro_habitacion PK, FK\n        tinyint nro_cama PK\n        varchar estado_cama\n    }\n    ESPECIALIDAD {\n        int id_especialidad PK\n        varchar nombre_especialidad\n        varchar descripcion_especialidad\n    }\n    SE_ESPECIALIZA {\n        int matricula PK, FK\n        int id_especialidad PK, FK\n        boolean hace_guardia\n    }\n    PERIODO_DE_VACACIONES {\n        int matricula PK, FK\n        int nro_vacacion PK\n        date fecha_inicio_vac\n        date fecha_fin_vac\n    }\n    TURNO {\n        int id_turno PK\n        date fecha_turno\n        time hora_inicio_turno\n        time hora_fin_turno\n    }\n    HACE_GUARDIA_EN {\n        int matricula PK, FK\n        int id_especialidad PK, FK\n        int id_turno PK, FK\n    }\n    RONDA {\n        int cod_ronda PK\n        int id_turno FK\n        char dia_sem\n    }\n    ES_PUNTO_DE_CONTROL_DE {\n        int cod_ronda PK, FK\n        int nro_habitacion PK, FK\n    }\n    RECORRIDO {\n        int id_recorrido PK\n        date fecha_recorrido\n        time hora_recorrido\n        int cod_ronda FK\n        int matricula FK\n        int id_especialidad FK\n    }\n    COMENTARIO {\n        int id_coment PK\n        varchar texto\n    }\n    REGISTRA {\n        int id_int PK, FK\n        int id_coment PK, FK\n        int id_recorrido FK\n    }\n\n    PERSONA ||--o| PACIENTE : \&quot;puede ser\&quot;\n    PERSONA ||--o| MEDICO : \&quot;puede ser\&quot;\n    PACIENTE ||--o{ INTERNACION : \&quot;tiene\&quot;\n    MEDICO o|--o{ INTERNACION : \&quot;es medico principal\&quot;\n    INTERNACION ||--o{ ASIGNADO_A : \&quot;registra\&quot;\n    CAMA ||--o{ ASIGNADO_A : \&quot;es asignada\&quot;\n    SECTOR ||--o{ HABITACION : \&quot;contiene\&quot;\n    HABITACION ||--o{ CAMA : \&quot;contiene\&quot;\n    MEDICO ||--o{ SE_ESPECIALIZA : \&quot;se especializa\&quot;\n    ESPECIALIDAD ||--o{ SE_ESPECIALIZA : \&quot;incluye\&quot;\n    MEDICO ||--o{ PERIODO_DE_VACACIONES : \&quot;tiene\&quot;\n    SE_ESPECIALIZA ||--o{ HACE_GUARDIA_EN : \&quot;realiza\&quot;\n    TURNO ||--o{ HACE_GUARDIA_EN : \&quot;corresponde\&quot;\n    TURNO ||--o{ RONDA : \&quot;define\&quot;\n    RONDA ||--o{ ES_PUNTO_DE_CONTROL_DE : \&quot;incluye\&quot;\n    HABITACION ||--o{ ES_PUNTO_DE_CONTROL_DE : \&quot;es controlada\&quot;\n    RONDA ||--o{ RECORRIDO : \&quot;origina\&quot;\n    SE_ESPECIALIZA ||--o{ RECORRIDO : \&quot;realiza\&quot;\n    INTERNACION ||--o{ REGISTRA : \&quot;recibe\&quot;\n    COMENTARIO ||--o{ REGISTRA : \&quot;se registra\&quot;\n    RECORRIDO ||--o{ REGISTRA : \&quot;contiene\&quot;&quot;,&#xa;  &quot;config&quot;: null&#xa;}" id="opoPzv0tGTHAfQG3zOTE-0">
          <mxCell connectable="0" parent="-1AeCxJBC5mr_1FuB3he-1" style="group;transparentBounds=1;editIcon=1;lockedGroup=0;groupPadding=10;" vertex="1">
            <mxGeometry as="geometry" />
          </mxCell>
        </UserObject>
        <UserObject label="PERSONA" mermaidId="n:PERSONA" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="PERSONA" id="-1AeCxJBC5mr_1FuB3he-2">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="301" width="269" x="354" y="10" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-3" parent="-1AeCxJBC5mr_1FuB3he-2" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-4" parent="-1AeCxJBC5mr_1FuB3he-3" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="82" as="geometry">
            <mxRectangle height="43" width="82" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-5" parent="-1AeCxJBC5mr_1FuB3he-3" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="tipo_doc" vertex="1">
          <mxGeometry height="43" width="144" x="82" as="geometry">
            <mxRectangle height="43" width="144" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-6" parent="-1AeCxJBC5mr_1FuB3he-3" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="226" as="geometry">
            <mxRectangle height="43" width="43" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-7" parent="-1AeCxJBC5mr_1FuB3he-2" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-8" parent="-1AeCxJBC5mr_1FuB3he-7" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="82" as="geometry">
            <mxRectangle height="43" width="82" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-9" parent="-1AeCxJBC5mr_1FuB3he-7" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_doc" vertex="1">
          <mxGeometry height="43" width="144" x="82" as="geometry">
            <mxRectangle height="43" width="144" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-10" parent="-1AeCxJBC5mr_1FuB3he-7" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="226" as="geometry">
            <mxRectangle height="43" width="43" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-11" parent="-1AeCxJBC5mr_1FuB3he-2" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-12" parent="-1AeCxJBC5mr_1FuB3he-11" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="82" as="geometry">
            <mxRectangle height="43" width="82" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-13" parent="-1AeCxJBC5mr_1FuB3he-11" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="apellido" vertex="1">
          <mxGeometry height="43" width="144" x="82" as="geometry">
            <mxRectangle height="43" width="144" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-14" parent="-1AeCxJBC5mr_1FuB3he-11" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="226" as="geometry">
            <mxRectangle height="43" width="43" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-15" parent="-1AeCxJBC5mr_1FuB3he-2" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-16" parent="-1AeCxJBC5mr_1FuB3he-15" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="82" as="geometry">
            <mxRectangle height="43" width="82" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-17" parent="-1AeCxJBC5mr_1FuB3he-15" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nombre_persona" vertex="1">
          <mxGeometry height="43" width="144" x="82" as="geometry">
            <mxRectangle height="43" width="144" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-18" parent="-1AeCxJBC5mr_1FuB3he-15" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="226" as="geometry">
            <mxRectangle height="43" width="43" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-19" parent="-1AeCxJBC5mr_1FuB3he-2" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="215" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-20" parent="-1AeCxJBC5mr_1FuB3he-19" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="boolean" vertex="1">
          <mxGeometry height="43" width="82" as="geometry">
            <mxRectangle height="43" width="82" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-21" parent="-1AeCxJBC5mr_1FuB3he-19" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="es_paciente" vertex="1">
          <mxGeometry height="43" width="144" x="82" as="geometry">
            <mxRectangle height="43" width="144" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-22" parent="-1AeCxJBC5mr_1FuB3he-19" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="226" as="geometry">
            <mxRectangle height="43" width="43" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="uXCDc9_oWq-3Fe-LzV7L-0" parent="-1AeCxJBC5mr_1FuB3he-2" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="258" as="geometry" />
        </mxCell>
        <mxCell id="uXCDc9_oWq-3Fe-LzV7L-1" parent="uXCDc9_oWq-3Fe-LzV7L-0" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="boolean" vertex="1">
          <mxGeometry height="43" width="82" as="geometry">
            <mxRectangle height="43" width="82" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="uXCDc9_oWq-3Fe-LzV7L-2" parent="uXCDc9_oWq-3Fe-LzV7L-0" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="activo" vertex="1">
          <mxGeometry height="43" width="144" x="82" as="geometry">
            <mxRectangle height="43" width="144" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <mxCell id="uXCDc9_oWq-3Fe-LzV7L-3" parent="uXCDc9_oWq-3Fe-LzV7L-0" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" vertex="1">
          <mxGeometry height="43" width="43" x="226" as="geometry">
            <mxRectangle height="43" width="43" as="alternateBounds" />
          </mxGeometry>
        </mxCell>
        <UserObject label="PACIENTE" mermaidId="n:PACIENTE" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="PACIENTE" id="-1AeCxJBC5mr_1FuB3he-23">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="215" width="299" x="10" y="850" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-24" parent="-1AeCxJBC5mr_1FuB3he-23" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="299" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-25" parent="-1AeCxJBC5mr_1FuB3he-24" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-26" parent="-1AeCxJBC5mr_1FuB3he-24" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="tipo_doc" vertex="1">
          <mxGeometry height="43" width="153" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-27" parent="-1AeCxJBC5mr_1FuB3he-24" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="232" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-28" parent="-1AeCxJBC5mr_1FuB3he-23" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="299" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-29" parent="-1AeCxJBC5mr_1FuB3he-28" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-30" parent="-1AeCxJBC5mr_1FuB3he-28" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_doc" vertex="1">
          <mxGeometry height="43" width="153" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-31" parent="-1AeCxJBC5mr_1FuB3he-28" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="232" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-32" parent="-1AeCxJBC5mr_1FuB3he-23" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="299" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-33" parent="-1AeCxJBC5mr_1FuB3he-32" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-34" parent="-1AeCxJBC5mr_1FuB3he-32" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_nacimiento" vertex="1">
          <mxGeometry height="43" width="153" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-35" parent="-1AeCxJBC5mr_1FuB3he-32" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="67" x="232" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-36" parent="-1AeCxJBC5mr_1FuB3he-23" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="299" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-37" parent="-1AeCxJBC5mr_1FuB3he-36" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="char" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-38" parent="-1AeCxJBC5mr_1FuB3he-36" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="sexo" vertex="1">
          <mxGeometry height="43" width="153" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-39" parent="-1AeCxJBC5mr_1FuB3he-36" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="67" x="232" as="geometry" />
        </mxCell>
        <UserObject label="MEDICO" mermaidId="n:MEDICO" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="MEDICO" id="-1AeCxJBC5mr_1FuB3he-40">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="344" width="246" x="783" y="387" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-41" parent="-1AeCxJBC5mr_1FuB3he-40" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="246" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-42" parent="-1AeCxJBC5mr_1FuB3he-41" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-43" parent="-1AeCxJBC5mr_1FuB3he-41" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="matricula" vertex="1">
          <mxGeometry height="43" width="124" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-44" parent="-1AeCxJBC5mr_1FuB3he-41" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="203" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-45" parent="-1AeCxJBC5mr_1FuB3he-40" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="246" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-46" parent="-1AeCxJBC5mr_1FuB3he-45" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-47" parent="-1AeCxJBC5mr_1FuB3he-45" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="cuil_cuit" vertex="1">
          <mxGeometry height="43" width="124" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-48" parent="-1AeCxJBC5mr_1FuB3he-45" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="203" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-49" parent="-1AeCxJBC5mr_1FuB3he-40" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="246" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-50" parent="-1AeCxJBC5mr_1FuB3he-49" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="image" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-51" parent="-1AeCxJBC5mr_1FuB3he-49" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="foto" vertex="1">
          <mxGeometry height="43" width="124" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-52" parent="-1AeCxJBC5mr_1FuB3he-49" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="203" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-53" parent="-1AeCxJBC5mr_1FuB3he-40" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="246" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-54" parent="-1AeCxJBC5mr_1FuB3he-53" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-55" parent="-1AeCxJBC5mr_1FuB3he-53" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="max_guardias" vertex="1">
          <mxGeometry height="43" width="124" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-56" parent="-1AeCxJBC5mr_1FuB3he-53" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="203" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-57" parent="-1AeCxJBC5mr_1FuB3he-40" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="246" y="215" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-58" parent="-1AeCxJBC5mr_1FuB3he-57" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-59" parent="-1AeCxJBC5mr_1FuB3he-57" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_ingreso" vertex="1">
          <mxGeometry height="43" width="124" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-60" parent="-1AeCxJBC5mr_1FuB3he-57" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="203" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-61" parent="-1AeCxJBC5mr_1FuB3he-40" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="246" y="258" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-62" parent="-1AeCxJBC5mr_1FuB3he-61" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-63" parent="-1AeCxJBC5mr_1FuB3he-61" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="tipo_doc" vertex="1">
          <mxGeometry height="43" width="124" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-64" parent="-1AeCxJBC5mr_1FuB3he-61" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="203" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-65" parent="-1AeCxJBC5mr_1FuB3he-40" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="246" y="301" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-66" parent="-1AeCxJBC5mr_1FuB3he-65" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-67" parent="-1AeCxJBC5mr_1FuB3he-65" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_doc" vertex="1">
          <mxGeometry height="43" width="124" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-68" parent="-1AeCxJBC5mr_1FuB3he-65" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="203" as="geometry" />
        </mxCell>
        <UserObject label="INTERNACION" mermaidId="n:INTERNACION" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="INTERNACION" id="-1AeCxJBC5mr_1FuB3he-69">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="301" width="262" x="33" y="1184" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-70" parent="-1AeCxJBC5mr_1FuB3he-69" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="262" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-71" parent="-1AeCxJBC5mr_1FuB3he-70" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-72" parent="-1AeCxJBC5mr_1FuB3he-70" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_int" vertex="1">
          <mxGeometry height="43" width="140" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-73" parent="-1AeCxJBC5mr_1FuB3he-70" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="219" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-74" parent="-1AeCxJBC5mr_1FuB3he-69" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="262" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-75" parent="-1AeCxJBC5mr_1FuB3he-74" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-76" parent="-1AeCxJBC5mr_1FuB3he-74" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_inicio_int" vertex="1">
          <mxGeometry height="43" width="140" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-77" parent="-1AeCxJBC5mr_1FuB3he-74" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="219" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-78" parent="-1AeCxJBC5mr_1FuB3he-69" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="262" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-79" parent="-1AeCxJBC5mr_1FuB3he-78" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-80" parent="-1AeCxJBC5mr_1FuB3he-78" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_fin_int" vertex="1">
          <mxGeometry height="43" width="140" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-81" parent="-1AeCxJBC5mr_1FuB3he-78" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="219" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-82" parent="-1AeCxJBC5mr_1FuB3he-69" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="262" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-83" parent="-1AeCxJBC5mr_1FuB3he-82" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-84" parent="-1AeCxJBC5mr_1FuB3he-82" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="tipo_doc" vertex="1">
          <mxGeometry height="43" width="140" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-85" parent="-1AeCxJBC5mr_1FuB3he-82" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="219" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-86" parent="-1AeCxJBC5mr_1FuB3he-69" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="262" y="215" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-87" parent="-1AeCxJBC5mr_1FuB3he-86" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-88" parent="-1AeCxJBC5mr_1FuB3he-86" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_doc" vertex="1">
          <mxGeometry height="43" width="140" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-89" parent="-1AeCxJBC5mr_1FuB3he-86" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="219" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-90" parent="-1AeCxJBC5mr_1FuB3he-69" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="262" y="258" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-91" parent="-1AeCxJBC5mr_1FuB3he-90" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-92" parent="-1AeCxJBC5mr_1FuB3he-90" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="matricula" vertex="1">
          <mxGeometry height="43" width="140" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-93" parent="-1AeCxJBC5mr_1FuB3he-90" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="219" as="geometry" />
        </mxCell>
        <UserObject label="ASIGNADO_A" mermaidId="n:ASIGNADO_A" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="ASIGNADO_A" id="-1AeCxJBC5mr_1FuB3he-94">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="258" width="287" x="20" y="1604" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-95" parent="-1AeCxJBC5mr_1FuB3he-94" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="287" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-96" parent="-1AeCxJBC5mr_1FuB3he-95" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-97" parent="-1AeCxJBC5mr_1FuB3he-95" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_int" vertex="1">
          <mxGeometry height="43" width="148" x="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-98" parent="-1AeCxJBC5mr_1FuB3he-95" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="220" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-99" parent="-1AeCxJBC5mr_1FuB3he-94" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="287" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-100" parent="-1AeCxJBC5mr_1FuB3he-99" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-101" parent="-1AeCxJBC5mr_1FuB3he-99" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_habitacion" vertex="1">
          <mxGeometry height="43" width="148" x="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-102" parent="-1AeCxJBC5mr_1FuB3he-99" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="220" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-103" parent="-1AeCxJBC5mr_1FuB3he-94" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="287" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-104" parent="-1AeCxJBC5mr_1FuB3he-103" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="tinyint" vertex="1">
          <mxGeometry height="43" width="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-105" parent="-1AeCxJBC5mr_1FuB3he-103" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_cama" vertex="1">
          <mxGeometry height="43" width="148" x="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-106" parent="-1AeCxJBC5mr_1FuB3he-103" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="220" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-107" parent="-1AeCxJBC5mr_1FuB3he-94" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="287" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-108" parent="-1AeCxJBC5mr_1FuB3he-107" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-109" parent="-1AeCxJBC5mr_1FuB3he-107" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_asignacion" vertex="1">
          <mxGeometry height="43" width="148" x="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-110" parent="-1AeCxJBC5mr_1FuB3he-107" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="67" x="220" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-111" parent="-1AeCxJBC5mr_1FuB3he-94" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="287" y="215" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-112" parent="-1AeCxJBC5mr_1FuB3he-111" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="time" vertex="1">
          <mxGeometry height="43" width="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-113" parent="-1AeCxJBC5mr_1FuB3he-111" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="hora_asignacion" vertex="1">
          <mxGeometry height="43" width="148" x="72" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-114" parent="-1AeCxJBC5mr_1FuB3he-111" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="67" x="220" as="geometry" />
        </mxCell>
        <UserObject label="SECTOR" mermaidId="n:SECTOR" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="SECTOR" id="-1AeCxJBC5mr_1FuB3he-115">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="129" width="254" x="395" y="495" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-116" parent="-1AeCxJBC5mr_1FuB3he-115" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="254" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-117" parent="-1AeCxJBC5mr_1FuB3he-116" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-118" parent="-1AeCxJBC5mr_1FuB3he-116" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_sector" vertex="1">
          <mxGeometry height="43" width="132" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-119" parent="-1AeCxJBC5mr_1FuB3he-116" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="211" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-120" parent="-1AeCxJBC5mr_1FuB3he-115" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="254" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-121" parent="-1AeCxJBC5mr_1FuB3he-120" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-122" parent="-1AeCxJBC5mr_1FuB3he-120" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nombre_sector" vertex="1">
          <mxGeometry height="43" width="132" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-123" parent="-1AeCxJBC5mr_1FuB3he-120" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="211" as="geometry" />
        </mxCell>
        <UserObject label="HABITACION" mermaidId="n:HABITACION" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="HABITACION" id="-1AeCxJBC5mr_1FuB3he-124">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="215" width="231" x="606" y="850" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-125" parent="-1AeCxJBC5mr_1FuB3he-124" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="231" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-126" parent="-1AeCxJBC5mr_1FuB3he-125" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-127" parent="-1AeCxJBC5mr_1FuB3he-125" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_habitacion" vertex="1">
          <mxGeometry height="43" width="132" x="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-128" parent="-1AeCxJBC5mr_1FuB3he-125" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="188" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-129" parent="-1AeCxJBC5mr_1FuB3he-124" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="231" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-130" parent="-1AeCxJBC5mr_1FuB3he-129" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-131" parent="-1AeCxJBC5mr_1FuB3he-129" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="piso" vertex="1">
          <mxGeometry height="43" width="132" x="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-132" parent="-1AeCxJBC5mr_1FuB3he-129" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="188" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-133" parent="-1AeCxJBC5mr_1FuB3he-124" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="231" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-134" parent="-1AeCxJBC5mr_1FuB3he-133" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="char" vertex="1">
          <mxGeometry height="43" width="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-135" parent="-1AeCxJBC5mr_1FuB3he-133" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="orientacion" vertex="1">
          <mxGeometry height="43" width="132" x="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-136" parent="-1AeCxJBC5mr_1FuB3he-133" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="188" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-137" parent="-1AeCxJBC5mr_1FuB3he-124" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="231" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-138" parent="-1AeCxJBC5mr_1FuB3he-137" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-139" parent="-1AeCxJBC5mr_1FuB3he-137" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_sector" vertex="1">
          <mxGeometry height="43" width="132" x="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-140" parent="-1AeCxJBC5mr_1FuB3he-137" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="188" as="geometry" />
        </mxCell>
        <UserObject label="CAMA" mermaidId="n:CAMA" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="CAMA" id="-1AeCxJBC5mr_1FuB3he-141">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="172" width="278" x="583" y="1249" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-142" parent="-1AeCxJBC5mr_1FuB3he-141" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="278" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-143" parent="-1AeCxJBC5mr_1FuB3he-142" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-144" parent="-1AeCxJBC5mr_1FuB3he-142" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_habitacion" vertex="1">
          <mxGeometry height="43" width="132" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-145" parent="-1AeCxJBC5mr_1FuB3he-142" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="211" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-146" parent="-1AeCxJBC5mr_1FuB3he-141" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="278" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-147" parent="-1AeCxJBC5mr_1FuB3he-146" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="tinyint" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-148" parent="-1AeCxJBC5mr_1FuB3he-146" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_cama" vertex="1">
          <mxGeometry height="43" width="132" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-149" parent="-1AeCxJBC5mr_1FuB3he-146" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="67" x="211" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-150" parent="-1AeCxJBC5mr_1FuB3he-141" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="278" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-151" parent="-1AeCxJBC5mr_1FuB3he-150" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-152" parent="-1AeCxJBC5mr_1FuB3he-150" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="estado_cama" vertex="1">
          <mxGeometry height="43" width="132" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-153" parent="-1AeCxJBC5mr_1FuB3he-150" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="67" x="211" as="geometry" />
        </mxCell>
        <UserObject label="ESPECIALIDAD" mermaidId="n:ESPECIALIDAD" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="ESPECIALIDAD" id="-1AeCxJBC5mr_1FuB3he-154">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="172" width="326" x="1994" y="473" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-155" parent="-1AeCxJBC5mr_1FuB3he-154" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="326" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-156" parent="-1AeCxJBC5mr_1FuB3he-155" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-157" parent="-1AeCxJBC5mr_1FuB3he-155" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_especialidad" vertex="1">
          <mxGeometry height="43" width="204" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-158" parent="-1AeCxJBC5mr_1FuB3he-155" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="283" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-159" parent="-1AeCxJBC5mr_1FuB3he-154" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="326" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-160" parent="-1AeCxJBC5mr_1FuB3he-159" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-161" parent="-1AeCxJBC5mr_1FuB3he-159" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nombre_especialidad" vertex="1">
          <mxGeometry height="43" width="204" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-162" parent="-1AeCxJBC5mr_1FuB3he-159" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="283" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-163" parent="-1AeCxJBC5mr_1FuB3he-154" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="326" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-164" parent="-1AeCxJBC5mr_1FuB3he-163" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-165" parent="-1AeCxJBC5mr_1FuB3he-163" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="descripcion_especialidad" vertex="1">
          <mxGeometry height="43" width="204" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-166" parent="-1AeCxJBC5mr_1FuB3he-163" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="283" as="geometry" />
        </mxCell>
        <UserObject label="SE_ESPECIALIZA" mermaidId="n:SE_ESPECIALIZA" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="SE_ESPECIALIZA" id="-1AeCxJBC5mr_1FuB3he-167">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="172" width="285" x="1627" y="872" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-168" parent="-1AeCxJBC5mr_1FuB3he-167" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="285" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-169" parent="-1AeCxJBC5mr_1FuB3he-168" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="82" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-170" parent="-1AeCxJBC5mr_1FuB3he-168" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="matricula" vertex="1">
          <mxGeometry height="43" width="136" x="82" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-171" parent="-1AeCxJBC5mr_1FuB3he-168" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="218" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-172" parent="-1AeCxJBC5mr_1FuB3he-167" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="285" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-173" parent="-1AeCxJBC5mr_1FuB3he-172" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="82" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-174" parent="-1AeCxJBC5mr_1FuB3he-172" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_especialidad" vertex="1">
          <mxGeometry height="43" width="136" x="82" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-175" parent="-1AeCxJBC5mr_1FuB3he-172" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="218" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-176" parent="-1AeCxJBC5mr_1FuB3he-167" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="285" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-177" parent="-1AeCxJBC5mr_1FuB3he-176" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="boolean" vertex="1">
          <mxGeometry height="43" width="82" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-178" parent="-1AeCxJBC5mr_1FuB3he-176" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="hace_guardia" vertex="1">
          <mxGeometry height="43" width="136" x="82" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-179" parent="-1AeCxJBC5mr_1FuB3he-176" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="67" x="218" as="geometry" />
        </mxCell>
        <UserObject label="PERIODO_DE_VACACIONES" mermaidId="n:PERIODO_DE_VACACIONES" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="PERIODO_DE_VACACIONES" id="-1AeCxJBC5mr_1FuB3he-180">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="215" width="269" x="917" y="850" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-181" parent="-1AeCxJBC5mr_1FuB3he-180" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-182" parent="-1AeCxJBC5mr_1FuB3he-181" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="57" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-183" parent="-1AeCxJBC5mr_1FuB3he-181" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="matricula" vertex="1">
          <mxGeometry height="43" width="145" x="57" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-184" parent="-1AeCxJBC5mr_1FuB3he-181" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="202" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-185" parent="-1AeCxJBC5mr_1FuB3he-180" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-186" parent="-1AeCxJBC5mr_1FuB3he-185" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="57" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-187" parent="-1AeCxJBC5mr_1FuB3he-185" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_vacacion" vertex="1">
          <mxGeometry height="43" width="145" x="57" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-188" parent="-1AeCxJBC5mr_1FuB3he-185" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="67" x="202" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-189" parent="-1AeCxJBC5mr_1FuB3he-180" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-190" parent="-1AeCxJBC5mr_1FuB3he-189" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="57" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-191" parent="-1AeCxJBC5mr_1FuB3he-189" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_inicio_vac" vertex="1">
          <mxGeometry height="43" width="145" x="57" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-192" parent="-1AeCxJBC5mr_1FuB3he-189" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="67" x="202" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-193" parent="-1AeCxJBC5mr_1FuB3he-180" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="269" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-194" parent="-1AeCxJBC5mr_1FuB3he-193" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="57" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-195" parent="-1AeCxJBC5mr_1FuB3he-193" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_fin_vac" vertex="1">
          <mxGeometry height="43" width="145" x="57" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-196" parent="-1AeCxJBC5mr_1FuB3he-193" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="67" x="202" as="geometry" />
        </mxCell>
        <UserObject label="TURNO" mermaidId="n:TURNO" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="TURNO" id="-1AeCxJBC5mr_1FuB3he-197">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="215" width="252" x="1341" y="452" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-198" parent="-1AeCxJBC5mr_1FuB3he-197" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="252" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-199" parent="-1AeCxJBC5mr_1FuB3he-198" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-200" parent="-1AeCxJBC5mr_1FuB3he-198" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_turno" vertex="1">
          <mxGeometry height="43" width="151" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-201" parent="-1AeCxJBC5mr_1FuB3he-198" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="209" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-202" parent="-1AeCxJBC5mr_1FuB3he-197" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="252" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-203" parent="-1AeCxJBC5mr_1FuB3he-202" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-204" parent="-1AeCxJBC5mr_1FuB3he-202" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_turno" vertex="1">
          <mxGeometry height="43" width="151" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-205" parent="-1AeCxJBC5mr_1FuB3he-202" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="209" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-206" parent="-1AeCxJBC5mr_1FuB3he-197" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="252" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-207" parent="-1AeCxJBC5mr_1FuB3he-206" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="time" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-208" parent="-1AeCxJBC5mr_1FuB3he-206" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="hora_inicio_turno" vertex="1">
          <mxGeometry height="43" width="151" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-209" parent="-1AeCxJBC5mr_1FuB3he-206" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="209" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-210" parent="-1AeCxJBC5mr_1FuB3he-197" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="252" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-211" parent="-1AeCxJBC5mr_1FuB3he-210" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="time" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-212" parent="-1AeCxJBC5mr_1FuB3he-210" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="hora_fin_turno" vertex="1">
          <mxGeometry height="43" width="151" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-213" parent="-1AeCxJBC5mr_1FuB3he-210" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="209" as="geometry" />
        </mxCell>
        <UserObject label="HACE_GUARDIA_EN" mermaidId="n:HACE_GUARDIA_EN" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="HACE_GUARDIA_EN" id="-1AeCxJBC5mr_1FuB3he-214">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="172" width="248" x="1114" y="1249" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-215" parent="-1AeCxJBC5mr_1FuB3he-214" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="248" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-216" parent="-1AeCxJBC5mr_1FuB3he-215" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-217" parent="-1AeCxJBC5mr_1FuB3he-215" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="matricula" vertex="1">
          <mxGeometry height="43" width="136" x="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-218" parent="-1AeCxJBC5mr_1FuB3he-215" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="181" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-219" parent="-1AeCxJBC5mr_1FuB3he-214" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="248" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-220" parent="-1AeCxJBC5mr_1FuB3he-219" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-221" parent="-1AeCxJBC5mr_1FuB3he-219" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_especialidad" vertex="1">
          <mxGeometry height="43" width="136" x="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-222" parent="-1AeCxJBC5mr_1FuB3he-219" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="181" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-223" parent="-1AeCxJBC5mr_1FuB3he-214" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="248" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-224" parent="-1AeCxJBC5mr_1FuB3he-223" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-225" parent="-1AeCxJBC5mr_1FuB3he-223" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_turno" vertex="1">
          <mxGeometry height="43" width="136" x="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-226" parent="-1AeCxJBC5mr_1FuB3he-223" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="181" as="geometry" />
        </mxCell>
        <UserObject label="RONDA" mermaidId="n:RONDA" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="RONDA" id="-1AeCxJBC5mr_1FuB3he-227">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="172" width="199" x="1992" y="872" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-228" parent="-1AeCxJBC5mr_1FuB3he-227" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="199" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-229" parent="-1AeCxJBC5mr_1FuB3he-228" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-230" parent="-1AeCxJBC5mr_1FuB3he-228" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="cod_ronda" vertex="1">
          <mxGeometry height="43" width="100" x="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-231" parent="-1AeCxJBC5mr_1FuB3he-228" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="156" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-232" parent="-1AeCxJBC5mr_1FuB3he-227" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="199" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-233" parent="-1AeCxJBC5mr_1FuB3he-232" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-234" parent="-1AeCxJBC5mr_1FuB3he-232" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_turno" vertex="1">
          <mxGeometry height="43" width="100" x="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-235" parent="-1AeCxJBC5mr_1FuB3he-232" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="156" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-236" parent="-1AeCxJBC5mr_1FuB3he-227" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="199" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-237" parent="-1AeCxJBC5mr_1FuB3he-236" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="char" vertex="1">
          <mxGeometry height="43" width="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-238" parent="-1AeCxJBC5mr_1FuB3he-236" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="dia_sem" vertex="1">
          <mxGeometry height="43" width="100" x="56" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-239" parent="-1AeCxJBC5mr_1FuB3he-236" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="156" as="geometry" />
        </mxCell>
        <UserObject label="ES_PUNTO_DE_CONTROL_DE" mermaidId="n:ES_PUNTO_DE_CONTROL_DE" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="ES_PUNTO_DE_CONTROL_DE" id="-1AeCxJBC5mr_1FuB3he-240">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="129" width="253" x="1442" y="1270" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-241" parent="-1AeCxJBC5mr_1FuB3he-240" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="253" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-242" parent="-1AeCxJBC5mr_1FuB3he-241" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-243" parent="-1AeCxJBC5mr_1FuB3he-241" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="cod_ronda" vertex="1">
          <mxGeometry height="43" width="141" x="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-244" parent="-1AeCxJBC5mr_1FuB3he-241" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="186" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-245" parent="-1AeCxJBC5mr_1FuB3he-240" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="253" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-246" parent="-1AeCxJBC5mr_1FuB3he-245" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-247" parent="-1AeCxJBC5mr_1FuB3he-245" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="nro_habitacion" vertex="1">
          <mxGeometry height="43" width="141" x="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-248" parent="-1AeCxJBC5mr_1FuB3he-245" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="186" as="geometry" />
        </mxCell>
        <UserObject label="RECORRIDO" mermaidId="n:RECORRIDO" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="RECORRIDO" id="-1AeCxJBC5mr_1FuB3he-249">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="301" width="240" x="2077" y="1184" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-250" parent="-1AeCxJBC5mr_1FuB3he-249" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="240" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-251" parent="-1AeCxJBC5mr_1FuB3he-250" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-252" parent="-1AeCxJBC5mr_1FuB3he-250" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_recorrido" vertex="1">
          <mxGeometry height="43" width="139" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-253" parent="-1AeCxJBC5mr_1FuB3he-250" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="197" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-254" parent="-1AeCxJBC5mr_1FuB3he-249" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="240" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-255" parent="-1AeCxJBC5mr_1FuB3he-254" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="date" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-256" parent="-1AeCxJBC5mr_1FuB3he-254" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="fecha_recorrido" vertex="1">
          <mxGeometry height="43" width="139" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-257" parent="-1AeCxJBC5mr_1FuB3he-254" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="197" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-258" parent="-1AeCxJBC5mr_1FuB3he-249" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="240" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-259" parent="-1AeCxJBC5mr_1FuB3he-258" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="time" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-260" parent="-1AeCxJBC5mr_1FuB3he-258" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="hora_recorrido" vertex="1">
          <mxGeometry height="43" width="139" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-261" parent="-1AeCxJBC5mr_1FuB3he-258" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="197" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-262" parent="-1AeCxJBC5mr_1FuB3he-249" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="240" y="172" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-263" parent="-1AeCxJBC5mr_1FuB3he-262" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-264" parent="-1AeCxJBC5mr_1FuB3he-262" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="cod_ronda" vertex="1">
          <mxGeometry height="43" width="139" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-265" parent="-1AeCxJBC5mr_1FuB3he-262" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="197" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-266" parent="-1AeCxJBC5mr_1FuB3he-249" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="240" y="215" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-267" parent="-1AeCxJBC5mr_1FuB3he-266" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-268" parent="-1AeCxJBC5mr_1FuB3he-266" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="matricula" vertex="1">
          <mxGeometry height="43" width="139" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-269" parent="-1AeCxJBC5mr_1FuB3he-266" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="197" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-270" parent="-1AeCxJBC5mr_1FuB3he-249" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="240" y="258" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-271" parent="-1AeCxJBC5mr_1FuB3he-270" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-272" parent="-1AeCxJBC5mr_1FuB3he-270" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_especialidad" vertex="1">
          <mxGeometry height="43" width="139" x="58" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-273" parent="-1AeCxJBC5mr_1FuB3he-270" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="43" x="197" as="geometry" />
        </mxCell>
        <UserObject label="COMENTARIO" mermaidId="n:COMENTARIO" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="COMENTARIO" id="-1AeCxJBC5mr_1FuB3he-274">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="129" width="222" x="1775" y="1270" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-275" parent="-1AeCxJBC5mr_1FuB3he-274" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="222" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-276" parent="-1AeCxJBC5mr_1FuB3he-275" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-277" parent="-1AeCxJBC5mr_1FuB3he-275" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_coment" vertex="1">
          <mxGeometry height="43" width="100" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-278" parent="-1AeCxJBC5mr_1FuB3he-275" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK" vertex="1">
          <mxGeometry height="43" width="43" x="179" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-279" parent="-1AeCxJBC5mr_1FuB3he-274" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="222" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-280" parent="-1AeCxJBC5mr_1FuB3he-279" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="varchar" vertex="1">
          <mxGeometry height="43" width="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-281" parent="-1AeCxJBC5mr_1FuB3he-279" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="texto" vertex="1">
          <mxGeometry height="43" width="100" x="79" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-282" parent="-1AeCxJBC5mr_1FuB3he-279" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="" vertex="1">
          <mxGeometry height="43" width="43" x="179" as="geometry" />
        </mxCell>
        <UserObject label="REGISTRA" mermaidId="n:REGISTRA" mermaidBaseStyle="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" mermaidBaseValue="REGISTRA" id="-1AeCxJBC5mr_1FuB3he-283">
          <mxCell parent="opoPzv0tGTHAfQG3zOTE-0" style="shape=table;startSize=43;container=1;collapsible=0;childLayout=tableLayout;fixedRows=1;rowLines=1;fontSize=16;fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;strokeWidth=1;align=center;resizeLast=1;html=1;fillColor=light-dark(#ECECFF,#1f2020);strokeColor=light-dark(#9370DB,#cccccc);fontColor=light-dark(#333333,#cccccc);" vertex="1">
            <mxGeometry height="172" width="225" x="1881" y="1647" as="geometry" />
          </mxCell>
        </UserObject>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-284" parent="-1AeCxJBC5mr_1FuB3he-283" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="225" y="43" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-285" parent="-1AeCxJBC5mr_1FuB3he-284" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-286" parent="-1AeCxJBC5mr_1FuB3he-284" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_int" vertex="1">
          <mxGeometry height="43" width="113" x="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-287" parent="-1AeCxJBC5mr_1FuB3he-284" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="158" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-288" parent="-1AeCxJBC5mr_1FuB3he-283" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#F1F1FF,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="225" y="86" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-289" parent="-1AeCxJBC5mr_1FuB3he-288" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-290" parent="-1AeCxJBC5mr_1FuB3he-288" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_coment" vertex="1">
          <mxGeometry height="43" width="113" x="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-291" parent="-1AeCxJBC5mr_1FuB3he-288" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="PK,FK" vertex="1">
          <mxGeometry height="43" width="67" x="158" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-292" parent="-1AeCxJBC5mr_1FuB3he-283" style="shape=tableRow;horizontal=0;startSize=0;swimlaneHead=0;swimlaneBody=1;fillColor=light-dark(#ffffff,#1f2020);strokeColor=inherit;strokeWidth=1;collapsible=0;dropTarget=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;top=0;left=0;right=0;bottom=0;" vertex="1">
          <mxGeometry height="43" width="225" y="129" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-293" parent="-1AeCxJBC5mr_1FuB3he-292" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="int" vertex="1">
          <mxGeometry height="43" width="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-294" parent="-1AeCxJBC5mr_1FuB3he-292" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="id_recorrido" vertex="1">
          <mxGeometry height="43" width="113" x="45" as="geometry" />
        </mxCell>
        <mxCell id="-1AeCxJBC5mr_1FuB3he-295" parent="-1AeCxJBC5mr_1FuB3he-292" style="shape=partialRectangle;connectable=0;fillColor=none;strokeColor=light-dark(#9370DB,#cccccc);strokeWidth=1;fontColor=light-dark(#333333,#cccccc);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;top=1;left=1;bottom=1;right=1;align=left;spacingLeft=8;overflow=hidden;fontSize=16;" value="FK" vertex="1">
          <mxGeometry height="43" width="67" x="158" as="geometry" />
        </mxCell>
        <UserObject label="puede ser" mermaidId="e:PERSONA-&gt;PACIENTE#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToOne;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.16;exitY=1;entryX=0.5;entryY=0;" mermaidBaseValue="puede ser" id="-1AeCxJBC5mr_1FuB3he-296">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-2" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToOne;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.16;exitY=1;entryX=0.5;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-23">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="160" y="559" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="puede ser" mermaidId="e:PERSONA-&gt;MEDICO#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToOne;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.84;exitY=1;entryX=0.5;entryY=0;" mermaidBaseValue="puede ser" id="-1AeCxJBC5mr_1FuB3he-297">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-2" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToOne;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.84;exitY=1;entryX=0.5;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-40">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="906" y="328" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="tiene" mermaidId="e:PACIENTE-&gt;INTERNACION#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.5;entryY=0;" mermaidBaseValue="tiene" id="-1AeCxJBC5mr_1FuB3he-298">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-23" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.5;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-69">
            <mxGeometry relative="1" as="geometry" />
          </mxCell>
        </UserObject>
        <UserObject label="es medico principal" mermaidId="e:MEDICO-&gt;INTERNACION#0" mermaidBaseStyle="curved=1;startArrow=ERzeroToOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.16;exitY=1;entryX=0.84;entryY=0;" mermaidBaseValue="es medico principal" id="-1AeCxJBC5mr_1FuB3he-299">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-40" style="curved=1;startArrow=ERzeroToOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.16;exitY=1;entryX=0.84;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-69">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="253" y="958" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="registra" mermaidId="e:INTERNACION-&gt;ASIGNADO_A#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.5;entryY=0;" mermaidBaseValue="registra" id="-1AeCxJBC5mr_1FuB3he-300">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-69" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.5;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-94">
            <mxGeometry relative="1" as="geometry" />
          </mxCell>
        </UserObject>
        <UserObject label="es asignada" mermaidId="e:CAMA-&gt;ASIGNADO_A#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0;exitY=0.5;entryX=1;entryY=0.16;" mermaidBaseValue="es asignada" id="-1AeCxJBC5mr_1FuB3he-301">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-141" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0;exitY=0.5;entryX=1;entryY=0.16;" target="-1AeCxJBC5mr_1FuB3he-94">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="445" y="1335" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="contiene" mermaidId="e:SECTOR-&gt;HABITACION#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.5;entryY=0;" mermaidBaseValue="contiene" id="-1AeCxJBC5mr_1FuB3he-302">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-115" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.5;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-124">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="722" y="737" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="contiene" mermaidId="e:HABITACION-&gt;CAMA#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.5;entryY=0;" mermaidBaseValue="contiene" id="-1AeCxJBC5mr_1FuB3he-303">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-124" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.5;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-141">
            <mxGeometry relative="1" as="geometry" />
          </mxCell>
        </UserObject>
        <UserObject label="se especializa" mermaidId="e:MEDICO-&gt;SE_ESPECIALIZA#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.16;" mermaidBaseValue="se especializa" id="-1AeCxJBC5mr_1FuB3he-304">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-40" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.16;" target="-1AeCxJBC5mr_1FuB3he-167">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1328" y="900" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="incluye" mermaidId="e:ESPECIALIDAD-&gt;SE_ESPECIALIZA#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.84;entryY=0;" mermaidBaseValue="incluye" id="-1AeCxJBC5mr_1FuB3he-305">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-154" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.84;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-167">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="2157" y="759" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="tiene" mermaidId="e:MEDICO-&gt;PERIODO_DE_VACACIONES#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.84;exitY=1;entryX=0.5;entryY=0;" mermaidBaseValue="tiene" id="-1AeCxJBC5mr_1FuB3he-306">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-40" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.84;exitY=1;entryX=0.5;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-180">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1052" y="791" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="realiza" mermaidId="e:SE_ESPECIALIZA-&gt;HACE_GUARDIA_EN#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0;exitY=0.84;entryX=1;entryY=0.16;" mermaidBaseValue="realiza" id="-1AeCxJBC5mr_1FuB3he-307">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-167" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0;exitY=0.84;entryX=1;entryY=0.16;" target="-1AeCxJBC5mr_1FuB3he-214">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1495" y="1277" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="corresponde" mermaidId="e:TURNO-&gt;HACE_GUARDIA_EN#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.16;exitY=1;entryX=0.84;entryY=0;" mermaidBaseValue="corresponde" id="-1AeCxJBC5mr_1FuB3he-308">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-197" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.16;exitY=1;entryX=0.84;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-214">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1322" y="958" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="define" mermaidId="e:TURNO-&gt;RONDA#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.5;" mermaidBaseValue="define" id="-1AeCxJBC5mr_1FuB3he-309">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-197" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.5;" target="-1AeCxJBC5mr_1FuB3he-227">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1793" y="958" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="incluye" mermaidId="e:RONDA-&gt;ES_PUNTO_DE_CONTROL_DE#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0;exitY=0.84;entryX=1;entryY=0.16;" mermaidBaseValue="incluye" id="-1AeCxJBC5mr_1FuB3he-310">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-227" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0;exitY=0.84;entryX=1;entryY=0.16;" target="-1AeCxJBC5mr_1FuB3he-240">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1844" y="1291" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="es controlada" mermaidId="e:HABITACION-&gt;ES_PUNTO_DE_CONTROL_DE#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.16;" mermaidBaseValue="es controlada" id="-1AeCxJBC5mr_1FuB3he-311">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-124" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.16;" target="-1AeCxJBC5mr_1FuB3he-240">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1140" y="1291" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="origina" mermaidId="e:RONDA-&gt;RECORRIDO#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.84;exitY=1;entryX=0.16;entryY=0;" mermaidBaseValue="origina" id="-1AeCxJBC5mr_1FuB3he-312">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-227" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.84;exitY=1;entryX=0.16;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-249">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="2115" y="1114" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="realiza" mermaidId="e:SE_ESPECIALIZA-&gt;RECORRIDO#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.16;" mermaidBaseValue="realiza" id="-1AeCxJBC5mr_1FuB3he-313">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-167" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.16;" target="-1AeCxJBC5mr_1FuB3he-249">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1995" y="1232" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="recibe" mermaidId="e:INTERNACION-&gt;REGISTRA#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.16;" mermaidBaseValue="recibe" id="-1AeCxJBC5mr_1FuB3he-314">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-69" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=1;exitY=0.84;entryX=0;entryY=0.16;" target="-1AeCxJBC5mr_1FuB3he-283">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1088" y="1675" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="se registra" mermaidId="e:COMENTARIO-&gt;REGISTRA#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.16;entryY=0;" mermaidBaseValue="se registra" id="-1AeCxJBC5mr_1FuB3he-315">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-274" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.16;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-283">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="1886" y="1523" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
        <UserObject label="contiene" mermaidId="e:RECORRIDO-&gt;REGISTRA#0" mermaidBaseStyle="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.84;entryY=0;" mermaidBaseValue="contiene" id="-1AeCxJBC5mr_1FuB3he-316">
          <mxCell edge="1" parent="opoPzv0tGTHAfQG3zOTE-0" source="-1AeCxJBC5mr_1FuB3he-249" style="curved=1;startArrow=ERmandOne;startSize=14;endArrow=ERzeroToMany;endSize=14;strokeColor=light-dark(#333333,#cccccc);strokeWidth=1;html=1;fontSize=14;labelBackgroundColor=light-dark(#F8FFEC4D,#2a2a2a4D);fontFamily=Trebuchet MS,Verdana,Arial,sans-serif;fontColor=light-dark(#333333,#cccccc);exitX=0.5;exitY=1;entryX=0.84;entryY=0;" target="-1AeCxJBC5mr_1FuB3he-283">
            <mxGeometry relative="1" as="geometry">
              <Array as="points">
                <mxPoint x="2197" y="1566" />
              </Array>
            </mxGeometry>
          </mxCell>
        </UserObject>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>

```

### Claves principales y compuestas

| Relación | Clave primaria |
| --- | --- |
| `PERSONA` | (`tipo_doc`, `nro_doc`) |
| `PACIENTE` | (`tipo_doc`, `nro_doc`), también FK a `PERSONA` |
| `MEDICO` | `matricula` |
| `INTERNACION` | `id_int` |
| `ASIGNADO_A` | (`id_int`, `nro_cama`, `nro_habitacion`,`fecha_asignacion`, `hora_asignacion`) |
| `SECTOR` | `id_sector` |
| `HABITACION` | `nro_habitacion` |
| `CAMA` | (`nro_habitacion`, `nro_cama`) |
| `ESPECIALIDAD` | `id_especialidad` |
| `SE_ESPECIALIZA` | (`matricula`, `id_especialidad`) |
| `PERIODO_DE_VACACIONES` | (`matricula`, `nro_vacacion`) |
| `TURNO` | `id_turno` |
| `HACE_GUARDIA_EN` | (`matricula`, `id_turno`, `id_especialidad`) |
| `RONDA` | `cod_ronda` |
| `ES_PUNTO_DE_CONTROL_DE` | (`cod_ronda`, `nro_habitacion`) |
| `RECORRIDO` | `id_recorrido` |
| `COMENTARIO` | `id_coment` |
| `REGISTRA` | (`id_int`, `id_coment`) |


## 2. Hipótesis del modelo

Estas hipótesis describen el dominio y los datos esperados:

1. Una misma persona puede ser paciente y médico simultáneamente; se conserva
   una única fila en `PERSONA`.
2. No existen pacientes sin al menos una internación registrada.
3. Un médico puede tener cero, una o varias especialidades.
4. Los números de habitación son positivos, la centena indica piso y las unidades corresponden a números incrementales.
5. Cada habitación pertenece a un sector y cada cama pertenece a una
   habitación.
6. Una internación puede no tener comentarios.
7. Una internación puede tener varias asignaciones de cama, incluyendo un
   traslado y el posterior retorno a una cama ya utilizada.
8. Una cama no puede tener ocupantes superpuestos; su estado actual debe ser
   consistente con las asignaciones activas.
10. Un recorrido es realizado por un médico asociado a la especialidad
    correspondiente y pertenece a una ronda.
11. La fecha y hora del comentario son las del recorrido que lo originó; por lo tanto, el comentario no necesita una fecha propia.

Las hipótesis 2, 8 requieren reglas entre varias filas o tablas. No se
consideran garantizadas por las claves foráneas del modelo.

## 3. Restricciones de dominio y de integridad

### 3.1 Restricciones declaradas para el modelo

- `PERSONA.es_paciente` es booleano.
- `PACIENTE.sexo` solo admite `M` o `F`.
- `HABITACION.piso` debe ser mayor o igual que cero.
- `HABITACION.orientacion` solo admite `E`, `O`, `N` o `S`.
- `CAMA.nro_cama` debe ser mayor que cero y `estado_cama` debe ser `Libre` u
  `Ocupada`.
- `INTERNACION.fecha_fin_int` puede ser `NULL`; cuando se informa, no puede
  ser anterior a `fecha_inicio_int`.
- `PERIODO_DE_VACACIONES.nro_vacacion` puede comenzar en cero y
  `fecha_inicio_vac` debe ser anterior a `fecha_fin_vac`.
- `SE_ESPECIALIZA.hace_guardia` es booleano.
- `TURNO.hora_inicio_turno` y `hora_fin_turno` deben ser diferentes. Se
  permiten turnos que crucen medianoche.
- `RONDA.dia_sem` utiliza códigos de dos letras para los siete días acordados:
  `L`, `M`, `m`, `J`, `V`, `S`, `D`.
- Las claves foráneas deben conservar la identidad de personas, médicos,
  pacientes, camas, especialidades, turnos, rondas y recorridos relacionados.
- La planificación contempla tres turnos diarios por especialidad, evita días
    consecutivos y respeta vacaciones, máximos mensuales y disponibilidad.

- Debe existir al menos un médico disponible por especialidad en cada guardia.

- Un médico no puede atenderse a sí mismo.
- Fecha y hora de un recorrido no pueden ser futuras.

- Las rondas se definen por día de semana y turno. Una habitación no se repite
   dentro de una misma ronda y las habitaciones vacías se omiten del recorrido.
### 3.2 Estado del DDL vigente

El esquema actual contiene las 18 tablas y sus relaciones principales, pero
requiere estas verificaciones o ajustes antes de considerarlo completamente
alineado con el modelo:

| Tema | Estado del esquema vigente |
| --- | --- |
| Nombre de ingreso del médico | El SQL usa `fecha_de_ingreso`; el modelo acordado usa `fecha_ingreso`. |
| Número de habitación | El `CHECK >= 0` permite habitación `0`; debe exigirse un número positivo. |
| Número de cama | `TINYINT` permite `0` y no hay un `CHECK` que lo excluya. |
| Horas del turno | `fin >= inicio` permite duración cero y rechaza cruces de medianoche. |
| Identidad del médico y paciente | `MEDICO.nro_doc` e `INTERNACION.nro_doc` no son `NOT NULL` ni forman parte de sus PK. |
| Día de ronda | `RONDA.dia_sem` no es `NOT NULL`; el `CHECK` de valores no obliga a informarlo. |
| Claves candidatas | No están implementadas todas las unicidades indicadas por el modelo de referencia. |
| Indicador de paciente | No se garantiza que `PERSONA.es_paciente` coincida con una fila en `PACIENTE`. |
| Ocupación e internaciones | No se impiden asignaciones fuera de la internación, ocupantes superpuestos o médico igual al paciente. |
| Guardias y recorridos | No se validan días consecutivos, máximos, vacaciones, cobertura, fechas futuras ni correspondencia con turnos. |
| Borrado de personas | El trigger puede encontrar referencias históricas que impidan borrar todo el historial relacionado. |

Estas diferencias deben resolverse en el DDL, procedimientos o interfaces
transaccionales del equipo de base de datos. La aplicación no debe inventar
claves, consultar nombres físicos alternativos silenciosamente ni simular
atomicidad con varias consultas independientes. Ver
[`docs/solicitudes-db.md`](./solicitudes-db.md) para las tareas de integración
pendientes.

## 4. Reglas de interpretación para la aplicación

- Los datos clínicos se consultan siguiendo las claves y relaciones del modelo,
  no mediante nombres inferidos desde el frontend.
- El médico autor de un comentario se obtiene por
  `REGISTRA -> RECORRIDO -> MEDICO -> PERSONA`; no se usa el médico principal de
  la internación.
- Una internación existente sin comentarios devuelve una colección vacía; no
  representa una entidad inexistente.
- Las camas se identifican por (`nro_habitacion`, `nro_cama`) y las habitaciones
  por `nro_habitacion`.
- Las operaciones compuestas de ingreso, egreso, asignación o traslado deben
  ejecutarse mediante una interfaz transaccional provista por el equipo de DB.
- Las restricciones de negocio que no estén garantizadas por el DDL deben
  documentarse y validarse en la interfaz responsable, sin ocultar la
  diferencia entre una validación de aplicación y una garantía de base de datos.
